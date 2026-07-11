import { initializeApp } from "firebase/app";
import { getAuth } from "firebase/auth";
import { getFirestore, doc, updateDoc } from "firebase/firestore";
import { getMessaging, getToken, onMessage } from "firebase/messaging";

// Firebase web configuration
const firebaseConfig = {
  apiKey: "AIzaSyAhdCUTXJ94TsfSCkz36AAklQjn8WQb9d4",
  authDomain: "student-companion-new.firebaseapp.com",
  projectId: "student-companion-new",
  storageBucket: "student-companion-new.firebasestorage.app",
  messagingSenderId: "215963247714",
  appId: "1:215963247714:web:0c45e3091b94bae93b9d3b",
  measurementId: "G-6YG30BR9ED"
};

const app = initializeApp(firebaseConfig);

export const auth = getAuth(app);
export const db = getFirestore(app);

// Initialize FCM messaging only in supported browser environments
let messaging = null;
try {
  if (typeof window !== "undefined" && "serviceWorker" in navigator) {
    messaging = getMessaging(app);
  }
} catch (err) {
  console.warn("FCM messaging not supported in this environment:", err);
}

export { messaging };

/**
 * Request browser notification permission and retrieve the FCM registration token.
 *
 * IMPORTANT — VAPID Key Setup:
 * 1. Go to Firebase Console → Project Settings → Cloud Messaging
 * 2. Scroll to "Web Push Certificates" section
 * 3. Click "Generate key pair" (only do this once)
 * 4. Copy the key pair public key string
 * 5. Replace the VITE_FIREBASE_VAPID_KEY value in your .env file
 *    OR update the vapidKey string directly below.
 *
 * If you haven't set it yet, web push won't work (mobile app push via
 * the FCM Legacy API will still work for Android devices).
 */
export async function requestNotificationPermission() {
  if (!messaging) return null;

  try {
    const permission = await Notification.requestPermission();
    if (permission !== "granted") {
      console.warn("Notification permission denied by user.");
      return null;
    }

    // Use VITE env var if available, fall back to placeholder
    const vapidKey =
      import.meta.env?.VITE_FIREBASE_VAPID_KEY ||
      "REPLACE_WITH_YOUR_FIREBASE_VAPID_PUBLIC_KEY";

    if (vapidKey.startsWith("REPLACE_")) {
      console.warn(
        "⚠️ Web push is not configured. " +
        "Go to Firebase Console → Project Settings → Cloud Messaging → " +
        "Web Push Certificates → Generate key pair, then set " +
        "VITE_FIREBASE_VAPID_KEY in your .env.local file."
      );
      return null;
    }

    const token = await getToken(messaging, { vapidKey });
    return token;
  } catch (err) {
    console.error("Failed to get FCM token:", err);
    return null;
  }
}

/**
 * Listen for foreground messages (when the web app tab is open).
 * Shows a browser Notification API alert if permission was granted.
 */
export function onForegroundMessage(callback) {
  if (!messaging) return () => {};
  return onMessage(messaging, (payload) => {
    // Show native browser notification for foreground messages
    if (Notification.permission === "granted" && payload.notification) {
      new Notification(payload.notification.title || "EduNotify", {
        body: payload.notification.body || "",
        icon: "/favicon.ico",
      });
    }
    callback(payload);
  });
}

/**
 * Save an FCM web token to the user's Firestore document.
 */
export async function saveFcmTokenToFirestore(uid, token) {
  if (!uid || !token) return;
  try {
    await updateDoc(doc(db, "users", uid), { fcmToken: token });
  } catch (err) {
    console.warn("Failed to save FCM token to Firestore:", err);
  }
}
