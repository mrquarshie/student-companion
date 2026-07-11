import React, { useState } from "react";
import { auth, db } from "../firebase";
import { signInWithEmailAndPassword, createUserWithEmailAndPassword } from "firebase/auth";
import { doc, setDoc, getDoc } from "firebase/firestore";
import { LogIn, UserPlus, Shield, User, Users, Lock, Mail, Award } from "lucide-react";

export default function Auth({ onAuthSuccess }) {
  const [isRegister, setIsRegister] = useState(false);
  const [role, setRole] = useState("student");
  const [name, setName] = useState("");
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [confirmPassword, setConfirmPassword] = useState("");
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState("");

  const handleSubmit = async (e) => {
    e.preventDefault();
    setError("");
    setLoading(true);

    if (isRegister && password !== confirmPassword) {
      setError("Passwords do not match");
      setLoading(false);
      return;
    }

    try {
      if (isRegister) {
        // Firebase Auth signup
        const userCred = await createUserWithEmailAndPassword(auth, email, password);
        const user = userCred.user;

        // Save profile in Firestore
        const defaultCourses = role === "lecturer" 
          ? ["Database Systems", "Web Development", "Discrete Mathematics"] 
          : [];
        
        const userProfile = {
          uid: user.uid,
          name: name.trim(),
          email: email.trim(),
          role: role,
          courses: defaultCourses,
          level: "",
          programme: "",
          createdAt: new Date().toISOString()
        };

        await setDoc(doc(db, "users", user.uid), userProfile);
        onAuthSuccess(userProfile);
      } else {
        // Firebase Auth login
        const userCred = await signInWithEmailAndPassword(auth, email, password);
        const user = userCred.user;

        // Fetch profile
        const docRef = doc(db, "users", user.uid);
        const docSnap = await getDoc(docRef);

        if (docSnap.exists()) {
          onAuthSuccess(docSnap.data());
        } else {
          setError("User profile details not found in database.");
        }
      }
    } catch (err) {
      console.error(err);
      let errMsg = "An authentication error occurred. Please try again.";
      if (err.code === "auth/user-not-found" || err.code === "auth/wrong-password" || err.code === "auth/invalid-credential") {
        errMsg = "Incorrect email or password.";
      } else if (err.code === "auth/email-already-in-use") {
        errMsg = "An account already exists with this email.";
      } else if (err.code === "auth/weak-password") {
        errMsg = "Password must be at least 6 characters.";
      } else if (err.code === "auth/invalid-email") {
        errMsg = "Please enter a valid email address.";
      }
      setError(errMsg);
    } finally {
      setLoading(false);
    }
  };

  return (
    <div style={styles.authContainer} className="fade-in">
      <div style={styles.authCard} className="glass">
        <div style={styles.logoHeader}>
          <div style={styles.logoWrapper}>
            <Award size={36} color="#ffffff" />
          </div>
          <h2 style={styles.title}>EduNotify Web</h2>
          <p style={styles.subtitle}>
            {isRegister ? "Create a new companion account" : "Sign in to your companion account"}
          </p>
        </div>

        {error && <div style={styles.errorAlert}>{error}</div>}

        <form onSubmit={handleSubmit}>
          {isRegister && (
            <div className="form-group">
              <label className="form-label">Full Name</label>
              <div style={styles.inputIconWrapper}>
                <User size={18} style={styles.inputIcon} />
                <input
                  type="text"
                  placeholder="e.g. Ama Mensah"
                  className="form-input"
                  style={styles.inputWithIcon}
                  value={name}
                  onChange={(e) => setName(e.target.value)}
                  required
                />
              </div>
            </div>
          )}

          <div className="form-group">
            <label className="form-label">Email Address</label>
            <div style={styles.inputIconWrapper}>
              <Mail size={18} style={styles.inputIcon} />
              <input
                type="email"
                placeholder="your@email.com"
                className="form-input"
                style={styles.inputWithIcon}
                value={email}
                onChange={(e) => setEmail(e.target.value)}
                required
              />
            </div>
          </div>

          <div className="form-group">
            <label className="form-label">Password</label>
            <div style={styles.inputIconWrapper}>
              <Lock size={18} style={styles.inputIcon} />
              <input
                type="password"
                placeholder="••••••••"
                className="form-input"
                style={styles.inputWithIcon}
                value={password}
                onChange={(e) => setPassword(e.target.value)}
                required
              />
            </div>
          </div>

          {isRegister && (
            <>
              <div className="form-group">
                <label className="form-label">Confirm Password</label>
                <div style={styles.inputIconWrapper}>
                  <Lock size={18} style={styles.inputIcon} />
                  <input
                    type="password"
                    placeholder="••••••••"
                    className="form-input"
                    style={styles.inputWithIcon}
                    value={confirmPassword}
                    onChange={(e) => setConfirmPassword(e.target.value)}
                    required
                  />
                </div>
              </div>

              <div className="form-group">
                <label className="form-label">Register as</label>
                <div style={styles.roleContainer}>
                  <div
                    style={{
                      ...styles.roleChip,
                      ...(role === "student" ? styles.roleActive : {}),
                    }}
                    onClick={() => setRole("student")}
                  >
                    <User size={16} />
                    <span>Student</span>
                  </div>
                  <div
                    style={{
                      ...styles.roleChip,
                      ...(role === "lecturer" ? styles.roleActive : {}),
                    }}
                    onClick={() => setRole("lecturer")}
                  >
                    <Shield size={16} />
                    <span>Lecturer</span>
                  </div>
                  <div
                    style={{
                      ...styles.roleChip,
                      ...(role === "courseRep" ? styles.roleActive : {}),
                    }}
                    onClick={() => setRole("courseRep")}
                  >
                    <Users size={16} />
                    <span>Course Rep</span>
                  </div>
                </div>
              </div>
            </>
          )}

          <button type="submit" className="btn btn-primary" style={styles.submitBtn} disabled={loading}>
            {loading ? (
              <div style={styles.spinner} />
            ) : isRegister ? (
              <>
                <UserPlus size={18} />
                <span>CREATE ACCOUNT</span>
              </>
            ) : (
              <>
                <LogIn size={18} />
                <span>SIGN IN</span>
              </>
            )}
          </button>
        </form>

        <div style={styles.toggleFooter}>
          <p style={styles.toggleText}>
            {isRegister ? "Already have an account? " : "Don't have an account? "}
            <span style={styles.toggleLink} onClick={() => setIsRegister(!isRegister)}>
              {isRegister ? "Sign In" : "Sign Up"}
            </span>
          </p>
        </div>
      </div>
    </div>
  );
}

const styles = {
  authContainer: {
    display: "flex",
    alignItems: "center",
    justifyContent: "center",
    minHeight: "100vh",
    padding: "20px",
    background: "linear-gradient(135deg, #f0f4ff 0%, #ffffff 100%)",
  },
  authCard: {
    width: "100%",
    maxWidth: "460px",
    padding: "40px",
  },
  logoHeader: {
    textAlign: "center",
    marginBottom: "32px",
  },
  logoWrapper: {
    width: "68px",
    height: "68px",
    borderRadius: "20px",
    background: "linear-gradient(135deg, #1a73e8, #00bcd4)",
    display: "inline-flex",
    alignItems: "center",
    justifyContent: "center",
    marginBottom: "16px",
    boxShadow: "0 8px 24px rgba(26, 115, 232, 0.25)",
  },
  title: {
    fontSize: "1.75rem",
    fontWeight: 800,
    color: "var(--text-primary)",
    letterSpacing: "-0.5px",
  },
  subtitle: {
    fontSize: "0.9rem",
    color: "var(--text-secondary)",
    marginTop: "6px",
  },
  errorAlert: {
    backgroundColor: "rgba(229, 57, 53, 0.08)",
    border: "1px solid rgba(229, 57, 53, 0.2)",
    color: "var(--error)",
    padding: "12px 16px",
    borderRadius: "12px",
    fontSize: "0.85rem",
    fontWeight: 500,
    marginBottom: "24px",
    textAlign: "center",
  },
  inputIconWrapper: {
    position: "relative",
    width: "100%",
  },
  inputIcon: {
    position: "absolute",
    left: "16px",
    top: "50%",
    transform: "translateY(-50%)",
    color: "var(--primary)",
  },
  inputWithIcon: {
    paddingLeft: "48px",
  },
  roleContainer: {
    display: "flex",
    gap: "10px",
    marginTop: "8px",
  },
  roleChip: {
    flex: 1,
    display: "flex",
    flexDirection: "column",
    alignItems: "center",
    justifyContent: "center",
    padding: "10px 8px",
    borderRadius: "12px",
    border: "1.5px solid var(--border-light)",
    cursor: "pointer",
    fontSize: "0.75rem",
    fontWeight: 600,
    color: "var(--text-secondary)",
    backgroundColor: "#ffffff",
    transition: "all 0.2s ease",
    gap: "4px",
  },
  roleActive: {
    borderColor: "var(--primary)",
    backgroundColor: "var(--primary-glow)",
    color: "var(--primary)",
    boxShadow: "0 4px 12px rgba(26, 115, 232, 0.08)",
  },
  submitBtn: {
    marginTop: "24px",
  },
  toggleFooter: {
    marginTop: "24px",
    textAlign: "center",
  },
  toggleText: {
    fontSize: "0.85rem",
    color: "var(--text-secondary)",
  },
  toggleLink: {
    color: "var(--primary)",
    fontWeight: 700,
    cursor: "pointer",
    textDecoration: "underline",
  },
  spinner: {
    width: "20px",
    height: "20px",
    borderRadius: "50%",
    border: "2.5px solid rgba(255, 255, 255, 0.3)",
    borderTopColor: "#ffffff",
    animation: "spin 0.8s linear infinite",
  }
};
