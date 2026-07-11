import React, { useState, useEffect } from "react";
import { auth, db, requestNotificationPermission, saveFcmTokenToFirestore, onForegroundMessage } from "./firebase";
import { onAuthStateChanged } from "firebase/auth";
import { doc, getDoc } from "firebase/firestore";
import Auth from "./components/Auth";
import Onboarding from "./components/Onboarding";
import StudentDashboard from "./components/StudentDashboard";
import LecturerDashboard from "./components/LecturerDashboard";

export default function App() {
  const [userProfile, setUserProfile] = useState(null);
  const [checkingAuth, setCheckingAuth] = useState(true);
  const [theme, setTheme] = useState("light");

  // Track Firebase Auth state and request push notification permission
  useEffect(() => {
    const unsubscribe = onAuthStateChanged(auth, async (firebaseUser) => {
      if (firebaseUser) {
        // User logged in, fetch Firestore profile
        try {
          const docRef = doc(db, "users", firebaseUser.uid);
          const docSnap = await getDoc(docRef);
          if (docSnap.exists()) {
            const profile = { uid: firebaseUser.uid, ...docSnap.data() };
            setUserProfile(profile);

            // Request notification permission and subscribe to course topics
            const token = await requestNotificationPermission();
            if (token) {
              await saveFcmTokenToFirestore(firebaseUser.uid, token);
            }
          } else {
            // Profile not created yet (fresh registration)
            setUserProfile({
              uid: firebaseUser.uid,
              email: firebaseUser.email,
              name: "",
              role: "student",
              courses: [],
              level: "",
              faculty: "",
              programme: ""
            });
          }
        } catch (err) {
          console.error("Error fetching user profile:", err);
        }
      } else {
        // User logged out
        setUserProfile(null);
      }
      setCheckingAuth(false);
    });

    // Listen for foreground notifications
    const unsubForeground = onForegroundMessage((payload) => {
      console.log("Foreground notification received:", payload);
    });

    return () => {
      unsubscribe();
      if (typeof unsubForeground === "function") unsubForeground();
    };
  }, []);

  // Theme support toggle
  const toggleTheme = () => {
    const nextTheme = theme === "light" ? "dark" : "light";
    setTheme(nextTheme);
    document.documentElement.setAttribute("data-theme", nextTheme);
  };

  const handleLogout = async () => {
    try {
      await auth.signOut();
      setUserProfile(null);
    } catch (err) {
      console.error("Sign out error:", err);
    }
  };

  const handleOnboardingComplete = (updatedProfile) => {
    setUserProfile(updatedProfile);
  };

  const handleAuthSuccess = (profile) => {
    setUserProfile(profile);
  };

  if (checkingAuth) {
    return (
      <div style={styles.loadingScreen}>
        <div style={styles.loadingSpinner} />
        <p style={styles.loadingText}>Initializing EduNotify...</p>
      </div>
    );
  }

  // Auth Guard
  if (!userProfile) {
    return <Auth onAuthSuccess={handleAuthSuccess} />;
  }

  // Onboarding Guard (Students must choose faculty, level, programme and courses first)
  if (userProfile.role === "student" && (!userProfile.level || !userProfile.programme || !userProfile.courses || userProfile.courses.length === 0)) {
    return <Onboarding user={userProfile} onComplete={handleOnboardingComplete} />;
  }

  // Dashboard dispatch based on User Role
  if (userProfile.role === "lecturer" || userProfile.role === "courseRep") {
    return (
      <LecturerDashboard 
        user={userProfile} 
        onLogout={handleLogout} 
        toggleTheme={toggleTheme} 
        theme={theme} 
      />
    );
  }

  // Default: Student Role
  return (
    <StudentDashboard 
      user={userProfile} 
      onLogout={handleLogout} 
      toggleTheme={toggleTheme} 
      theme={theme} 
    />
  );
}

const styles = {
  loadingScreen: {
    display: "flex",
    flexDirection: "column",
    alignItems: "center",
    justifyContent: "center",
    minHeight: "100vh",
    backgroundColor: "#f8faff",
  },
  loadingSpinner: {
    width: "48px",
    height: "48px",
    borderRadius: "50%",
    border: "4px solid rgba(26, 115, 232, 0.1)",
    borderTopColor: "#1a73e8",
    animation: "spin 1s linear infinite",
  },
  loadingText: {
    marginTop: "16px",
    fontSize: "0.95rem",
    fontWeight: 600,
    color: "#5f6368",
    fontFamily: "'Outfit', sans-serif"
  }
};
