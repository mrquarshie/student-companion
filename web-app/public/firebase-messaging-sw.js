// Import and configure the Firebase SDK inside the service worker
importScripts("https://www.gstatic.com/firebasejs/10.6.0/firebase-app-compat.js");
importScripts("https://www.gstatic.com/firebasejs/10.6.0/firebase-messaging-compat.js");

// Initialize the Firebase app in the service worker
firebase.initializeApp({
  apiKey: "AIzaSyD_Vt2Fn0Kp3kmfJ9-wA7Myz-fkadP06fY",
  authDomain: "student-companion-84222.firebaseapp.com",
  projectId: "student-companion-84222",
  storageBucket: "student-companion-84222.firebasestorage.app",
  messagingSenderId: "994333690302",
  appId: "1:994333690302:web:a62b704c3e390c5b"
});

const messaging = firebase.messaging();

// Handle background notifications
messaging.onBackgroundMessage((payload) => {
  console.log("[firebase-messaging-sw.js] Received background message ", payload);
  
  const notificationTitle = payload.notification.title;
  const notificationOptions = {
    body: payload.notification.body,
    icon: "/logo.png",
    data: {
      url: payload.data?.click_action || "/"
    }
  };

  self.registration.showNotification(notificationTitle, notificationOptions);
});
