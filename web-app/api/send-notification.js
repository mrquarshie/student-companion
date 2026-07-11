/**
 * Vercel Serverless Function — /api/send-notification
 *
 * Sends FCM push notifications using the FCM HTTP v1 API (replaces the
 * deprecated legacy API). Uses a service account JSON for OAuth 2.0
 * authentication — no static server key required.
 *
 * Required environment variable in Vercel dashboard:
 *   FIREBASE_SERVICE_ACCOUNT  — the entire contents of your Firebase
 *                               service account JSON file, as a string.
 *
 * How to get the service account JSON:
 *   Firebase Console → Project Settings → Service accounts
 *   → Generate new private key → download the JSON file
 *   → Copy all its contents → paste as the env var value in Vercel
 *
 * Request body (JSON):
 *   { topic: string, title: string, body: string }
 */

export default async function handler(req, res) {
  // CORS headers
  res.setHeader("Access-Control-Allow-Origin", "*");
  res.setHeader("Access-Control-Allow-Methods", "POST, OPTIONS");
  res.setHeader("Access-Control-Allow-Headers", "Content-Type");

  if (req.method === "OPTIONS") return res.status(200).end();
  if (req.method !== "POST") {
    return res.status(405).json({ error: "Method not allowed" });
  }

  // Parse the service account JSON from env var
  const serviceAccountRaw = process.env.FIREBASE_SERVICE_ACCOUNT;
  if (!serviceAccountRaw) {
    console.error("FIREBASE_SERVICE_ACCOUNT environment variable is not set");
    return res.status(500).json({
      error: "Server misconfigured: service account not set",
    });
  }

  let serviceAccount;
  try {
    serviceAccount = JSON.parse(serviceAccountRaw);
  } catch (e) {
    console.error("Failed to parse FIREBASE_SERVICE_ACCOUNT JSON:", e);
    return res.status(500).json({ error: "Invalid service account JSON" });
  }

  const { topic, title, body } = req.body;
  if (!topic || !title || !body) {
    return res.status(400).json({ error: "Missing required fields: topic, title, body" });
  }

  // Sanitise topic name
  const safeTopic = topic
    .toLowerCase()
    .replace(/[^a-z0-9_-]/g, "_");

  try {
    // Step 1: Get a short-lived OAuth 2.0 access token using the service account
    const accessToken = await getAccessToken(serviceAccount);

    // Step 2: Send the FCM v1 message to the topic
    const projectId = serviceAccount.project_id;
    const fcmUrl = `https://fcm.googleapis.com/v1/projects/${projectId}/messages:send`;

    const fcmPayload = {
      message: {
        topic: safeTopic,
        notification: {
          title,
          body,
        },
        android: {
          priority: "high",
          notification: {
            channel_id: "edunotify_announcements",
            sound: "default",
            click_action: "FLUTTER_NOTIFICATION_CLICK",
          },
        },
        apns: {
          payload: {
            aps: {
              sound: "default",
              badge: 1,
            },
          },
        },
        webpush: {
          notification: {
            title,
            body,
            icon: "/favicon.ico",
          },
          fcm_options: {
            link: "/",
          },
        },
      },
    };

    const fcmResponse = await fetch(fcmUrl, {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        Authorization: `Bearer ${accessToken}`,
      },
      body: JSON.stringify(fcmPayload),
    });

    const fcmData = await fcmResponse.json();

    if (!fcmResponse.ok) {
      console.error("FCM v1 API error:", fcmData);
      return res.status(502).json({ error: "FCM API error", details: fcmData });
    }

    console.log(`FCM v1 push sent to topic "${safeTopic}":`, fcmData);
    return res.status(200).json({ success: true, topic: safeTopic, fcmResponse: fcmData });

  } catch (err) {
    console.error("Notification dispatch error:", err);
    return res.status(500).json({ error: "Internal error", message: err.message });
  }
}

/**
 * Generate a Google OAuth 2.0 access token from a service account JSON.
 * Uses a manually constructed JWT (no external libraries needed in Vercel).
 */
async function getAccessToken(serviceAccount) {
  const now = Math.floor(Date.now() / 1000);
  const expiry = now + 3600; // 1 hour

  const header = { alg: "RS256", typ: "JWT" };
  const payload = {
    iss: serviceAccount.client_email,
    scope: "https://www.googleapis.com/auth/firebase.messaging",
    aud: "https://oauth2.googleapis.com/token",
    iat: now,
    exp: expiry,
  };

  const encodedHeader = base64url(JSON.stringify(header));
  const encodedPayload = base64url(JSON.stringify(payload));
  const signingInput = `${encodedHeader}.${encodedPayload}`;

  // Sign with the service account private key using Web Crypto API
  const privateKey = await importPrivateKey(serviceAccount.private_key);
  const signature = await signData(privateKey, signingInput);
  const jwt = `${signingInput}.${signature}`;

  // Exchange JWT for access token
  const tokenResponse = await fetch("https://oauth2.googleapis.com/token", {
    method: "POST",
    headers: { "Content-Type": "application/x-www-form-urlencoded" },
    body: new URLSearchParams({
      grant_type: "urn:ietf:params:oauth:grant-type:jwt-bearer",
      assertion: jwt,
    }),
  });

  const tokenData = await tokenResponse.json();
  if (!tokenResponse.ok || !tokenData.access_token) {
    throw new Error(`Failed to get access token: ${JSON.stringify(tokenData)}`);
  }

  return tokenData.access_token;
}

function base64url(str) {
  const base64 = btoa(unescape(encodeURIComponent(str)));
  return base64.replace(/\+/g, "-").replace(/\//g, "_").replace(/=/g, "");
}

function base64urlFromBuffer(buffer) {
  const bytes = new Uint8Array(buffer);
  let binary = "";
  bytes.forEach((b) => (binary += String.fromCharCode(b)));
  return btoa(binary).replace(/\+/g, "-").replace(/\//g, "_").replace(/=/g, "");
}

async function importPrivateKey(pem) {
  // Strip PEM headers/footers and decode base64
  const pemContents = pem
    .replace(/-----BEGIN PRIVATE KEY-----/, "")
    .replace(/-----END PRIVATE KEY-----/, "")
    .replace(/\s/g, "");

  const binaryDer = Uint8Array.from(atob(pemContents), (c) => c.charCodeAt(0));

  return crypto.subtle.importKey(
    "pkcs8",
    binaryDer.buffer,
    { name: "RSASSA-PKCS1-v1_5", hash: "SHA-256" },
    false,
    ["sign"]
  );
}

async function signData(privateKey, data) {
  const encoder = new TextEncoder();
  const signatureBuffer = await crypto.subtle.sign(
    "RSASSA-PKCS1-v1_5",
    privateKey,
    encoder.encode(data)
  );
  return base64urlFromBuffer(signatureBuffer);
}
