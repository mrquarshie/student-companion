import React, { useState, useEffect } from "react";
import { db } from "../firebase";
import { collection, query, addDoc, onSnapshot, doc, deleteDoc, orderBy } from "firebase/firestore";
import { allCourseNames } from "../data/cuData";
import { 
  Home, Megaphone, User, LogOut, BookOpen, Clock, PlusCircle, Trash2, 
  Award, Calendar, Bell, Moon, Sun, Send, MessageSquare 
} from "lucide-react";

export default function LecturerDashboard({ user, onLogout, toggleTheme, theme }) {
  const [activeTab, setActiveTab] = useState("dashboard");
  const [announcements, setAnnouncements] = useState([]);
  const [loading, setLoading] = useState(true);
  
  // Announcement creation form state
  const [title, setTitle] = useState("");
  const [selectedCourse, setSelectedCourse] = useState("");
  const [selectedLevel, setSelectedLevel] = useState("100 Level");
  const [message, setMessage] = useState("");
  const [sending, setSending] = useState(false);
  const [sendSuccess, setSendSuccess] = useState(false);

  // All CUG course names (across all faculties/programmes)
  const availableCourses = allCourseNames;

  const levels = ["100 Level", "200 Level", "300 Level", "400 Level"];

  // Stream all announcements from Firestore to calculate counts and display management list
  useEffect(() => {
    const q = query(collection(db, "announcements"), orderBy("postedAt", "desc"));
    const unsubscribe = onSnapshot(q, (snapshot) => {
      const list = snapshot.docs.map(doc => ({
        id: doc.id,
        ...doc.data(),
        postedAt: doc.data().postedAt?.toDate() || new Date()
      }));
      setAnnouncements(list);
      setLoading(false);
    }, (err) => {
      console.error("Firestore stream error:", err);
      setLoading(false);
    });

    return () => unsubscribe();
  }, []);

  const handleCreateAnnouncement = async (e) => {
    e.preventDefault();
    if (!title.trim() || !message.trim()) return;

    setSending(true);
    setSendSuccess(false);

    try {
      const newAnn = {
        title: title.trim(),
        message: message.trim(),
        course: selectedCourse,
        level: selectedLevel,
        postedBy: user.name,
        postedById: user.uid,
        postedAt: new Date(),
        readByStudents: [] // Track read receipts
      };

      // Write to Firestore
      await addDoc(collection(db, "announcements"), newAnn);

      // Send real push notification via Vercel serverless function
      const topicName = `course_${selectedCourse.toLowerCase().replace(/[^a-z0-9]/g, "_")}`;
      try {
        await fetch("/api/send-notification", {
          method: "POST",
          headers: { "Content-Type": "application/json" },
          body: JSON.stringify({
            topic: topicName,
            title: `📢 ${selectedCourse}: ${title}`,
            body: message,
          }),
        });
      } catch (notifyErr) {
        console.warn("Push notification dispatch failed:", notifyErr);
      }

      setSendSuccess(true);
      setTitle("");
      setMessage("");
      
      // Auto dismiss success banner after 4 seconds
      setTimeout(() => setSendSuccess(false), 4000);
    } catch (err) {
      console.error("Failed to post announcement:", err);
      alert("Error posting announcement. Please try again.");
    } finally {
      setSending(false);
    }
  };

  const handleDeleteAnnouncement = async (id) => {
    if (!window.confirm("Are you sure you want to delete this announcement? This action is permanent.")) return;
    try {
      await deleteDoc(doc(db, "announcements", id));
    } catch (err) {
      console.error("Failed to delete document:", err);
      alert("Failed to delete the announcement. Please try again.");
    }
  };

  // Stats filter
  const myAnnouncements = announcements.filter(a => a.postedById === user.uid);

  return (
    <div className="app-container">
      {/* Sidebar Navigation */}
      <aside style={styles.sidebar} className="glass">
        <div style={styles.sidebarHeader}>
          <div style={styles.sidebarLogo}>
            <Award size={24} color="#ffffff" />
          </div>
          <span style={styles.sidebarTitle}>EduNotify</span>
        </div>

        <nav style={styles.navMenu}>
          <div 
            style={{...styles.navItem, ...(activeTab === "dashboard" ? styles.navItemActive : {})}}
            onClick={() => setActiveTab("dashboard")}
          >
            <Home size={18} />
            <span>Dashboard</span>
          </div>

          <div 
            style={{...styles.navItem, ...(activeTab === "create" ? styles.navItemActive : {})}}
            onClick={() => setActiveTab("create")}
          >
            <PlusCircle size={18} />
            <span>Create Alert</span>
          </div>

          <div 
            style={{...styles.navItem, ...(activeTab === "manage" ? styles.navItemActive : {})}}
            onClick={() => setActiveTab("manage")}
          >
            <Megaphone size={18} />
            <span>Manage Alerts</span>
          </div>

          <div 
            style={{...styles.navItem, ...(activeTab === "profile" ? styles.navItemActive : {})}}
            onClick={() => setActiveTab("profile")}
          >
            <User size={18} />
            <span>Profile</span>
          </div>
        </nav>

        <div style={styles.sidebarFooter}>
          <div style={styles.themeToggle} onClick={toggleTheme}>
            {theme === "dark" ? <Sun size={18} color="#ffc107" /> : <Moon size={18} />}
            <span>{theme === "dark" ? "Light Mode" : "Dark Mode"}</span>
          </div>
          <div style={styles.logoutBtn} onClick={onLogout}>
            <LogOut size={18} />
            <span>Sign Out</span>
          </div>
        </div>
      </aside>

      {/* Main Content Area */}
      <main className="main-content">
        {activeTab === "dashboard" && (
          <div className="fade-in">
            <header style={styles.header}>
              <div>
                <h1 style={styles.headerGreeting}>Welcome, {user.name} 👋</h1>
                <p style={styles.headerMuted}>{user.role === "lecturer" ? "Lecturer Console" : "Course Representative Console"}</p>
              </div>
              <div style={styles.headerInfo}>
                <Calendar size={18} />
                <span>{new Date().toLocaleDateString("en-US", { weekday: 'long', month: 'short', day: 'numeric' })}</span>
              </div>
            </header>

            {/* Stats Overview */}
            <div className="stats-container">
              <div style={{ ...styles.dashboardStatCard, background: "linear-gradient(135deg, #1a73e8, #00bcd4)" }}>
                <div style={styles.statIconWrapper}>
                  <BookOpen size={24} color="#fff" />
                </div>
                <div>
                  <h3 style={styles.statVal}>{user.courses.length}</h3>
                  <p style={styles.statLabel}>Assigned Courses</p>
                </div>
              </div>

              <div style={{ ...styles.dashboardStatCard, background: "linear-gradient(135deg, #009688, #4caf50)" }}>
                <div style={styles.statIconWrapper}>
                  <Bell size={24} color="#fff" />
                </div>
                <div>
                  <h3 style={styles.statVal}>{myAnnouncements.length}</h3>
                  <p style={styles.statLabel}>Alerts Dispatched</p>
                </div>
              </div>
            </div>

            {/* Quick Actions List */}
            <div className="dashboard-grid" style={{ gridTemplateColumns: "1fr" }}>
              <div className="glass" style={styles.quickActionsContainer}>
                <h2 style={styles.sectionTitle}>Dashboard Quick Actions</h2>
                <div style={styles.actionGrid}>
                  <div style={styles.actionCard} onClick={() => setActiveTab("create")}>
                    <PlusCircle size={32} color="var(--primary)" />
                    <h4>Create Announcement</h4>
                    <p>Dispatch push notifications to students</p>
                  </div>
                  <div style={styles.actionCard} onClick={() => setActiveTab("manage")}>
                    <Megaphone size={32} color="var(--secondary)" />
                    <h4>Manage Notifications</h4>
                    <p>View list, delete posts and view read receipts</p>
                  </div>
                </div>
              </div>
            </div>
          </div>
        )}

        {/* Tab: Create Announcement */}
        {activeTab === "create" && (
          <div className="fade-in" style={styles.formContainer}>
            <div className="glass" style={styles.formCard}>
              <h2 style={styles.formCardTitle}>Post New Announcement</h2>
              <p style={styles.formCardSubtitle}>
                Students subscribed to the selected course topic will receive an instant browser push notification.
              </p>

              {sendSuccess && (
                <div style={styles.successAlert}>
                  ✓ Announcement posted to database and push notification payload dispatched!
                </div>
              )}

              <form onSubmit={handleCreateAnnouncement}>
                <div className="form-group">
                  <label className="form-label">Announcement Title</label>
                  <input
                    type="text"
                    placeholder="e.g. Assignment 2 posted"
                    className="form-input"
                    value={title}
                    onChange={(e) => setTitle(e.target.value)}
                    required
                  />
                </div>

                <div style={styles.row}>
                  <div className="form-group" style={{ flex: 1 }}>
                    <label className="form-label">Target Course</label>
                    <select
                      value={selectedCourse}
                      onChange={(e) => setSelectedCourse(e.target.value)}
                      className="form-input"
                    >
                      {availableCourses.map(course => (
                        <option key={course} value={course}>{course}</option>
                      ))}
                    </select>
                  </div>

                  <div className="form-group" style={{ flex: 1 }}>
                    <label className="form-label">Target Level</label>
                    <select
                      value={selectedLevel}
                      onChange={(e) => setSelectedLevel(e.target.value)}
                      className="form-input"
                    >
                      {levels.map(level => (
                        <option key={level} value={level}>{level}</option>
                      ))}
                    </select>
                  </div>
                </div>

                <div className="form-group">
                  <label className="form-label">Message Details</label>
                  <textarea
                    placeholder="Type details of your announcement..."
                    className="form-input"
                    rows="6"
                    style={styles.textarea}
                    value={message}
                    onChange={(e) => setMessage(e.target.value)}
                    required
                  />
                </div>

                <button type="submit" className="btn btn-primary" style={styles.submitBtn} disabled={sending}>
                  {sending ? (
                    <div style={styles.spinner} />
                  ) : (
                    <>
                      <Send size={18} />
                      <span>DISPATCH ALERT</span>
                    </>
                  )}
                </button>
              </form>
            </div>
          </div>
        )}

        {/* Tab: Manage Announcements */}
        {activeTab === "manage" && (
          <div className="fade-in">
            <header style={styles.header}>
              <div>
                <h1 style={styles.pageTitle}>Manage Announcements</h1>
                <p style={styles.headerMuted}>View your posted logs and delete records</p>
              </div>
            </header>

            {loading ? (
              <div style={styles.centerLoading}>Loading alerts database...</div>
            ) : (
              <div style={styles.annList}>
                {myAnnouncements.map(ann => (
                  <div key={ann.id} className="glass" style={styles.manageCard}>
                    <div style={styles.manageCardHeader}>
                      <span style={styles.courseBadge}>{ann.course}</span>
                      <span style={styles.levelBadge}>{ann.level}</span>
                      <span style={styles.annTime}>{new Date(ann.postedAt).toLocaleString()}</span>
                    </div>
                    <h3 style={styles.manageCardTitle}>{ann.title}</h3>
                    <p style={styles.manageCardText}>{ann.message}</p>
                    <div style={styles.manageCardFooter}>
                      <div style={styles.readReceipts}>
                        <MessageSquare size={14} />
                        <span>Read by {ann.readByStudents?.length || 0} students</span>
                      </div>
                      <button 
                        style={styles.deleteBtn}
                        onClick={() => handleDeleteAnnouncement(ann.id)}
                      >
                        <Trash2 size={16} />
                        <span>Delete</span>
                      </button>
                    </div>
                  </div>
                ))}

                {myAnnouncements.length === 0 && (
                  <div className="glass" style={styles.emptyContainer}>
                    You have not posted any announcements yet.
                  </div>
                )}
              </div>
            )}
          </div>
        )}

        {/* Tab: Profile */}
        {activeTab === "profile" && (
          <div className="fade-in" style={styles.profileContainer}>
            <div className="glass" style={styles.profileCard}>
              <div style={styles.profileHeader}>
                <div style={styles.profileAvatar}>
                  <User size={48} color="#fff" />
                </div>
                <h2 style={styles.profileName}>{user.name}</h2>
                <p style={styles.profileEmail}>{user.email}</p>
                <div style={styles.profileBadge}>{user.role === "lecturer" ? "Lecturer" : "Course Representative"}</div>
              </div>

              <div style={styles.profileInfoList}>
                <div style={styles.profileInfoItem}>
                  <span style={styles.infoLabel}>Role Category</span>
                  <span style={styles.infoValue}>{user.role === "lecturer" ? "Academic Lecturer" : "Student Representative"}</span>
                </div>
                <div style={styles.profileInfoItem}>
                  <span style={styles.infoLabel}>Assigned Courses</span>
                  <div style={styles.profileCoursesList}>
                    {user.courses.map(c => (
                      <span key={c} style={styles.profileCourseBadge}>{c}</span>
                    ))}
                  </div>
                </div>
              </div>
            </div>
          </div>
        )}
      </main>
    </div>
  );
}

const styles = {
  sidebar: {
    width: "280px",
    display: "flex",
    flexDirection: "column",
    padding: "32px 24px",
    minHeight: "100vh",
    borderRadius: "0",
    borderTop: "none",
    borderBottom: "none",
    borderLeft: "none",
    height: "100vh",
    position: "sticky",
    top: 0
  },
  sidebarHeader: {
    display: "flex",
    alignItems: "center",
    gap: "12px",
    marginBottom: "48px"
  },
  sidebarLogo: {
    width: "38px",
    height: "38px",
    borderRadius: "10px",
    background: "linear-gradient(135deg, #1a73e8, #00bcd4)",
    display: "flex",
    alignItems: "center",
    justifyContent: "center"
  },
  sidebarTitle: {
    fontSize: "1.25rem",
    fontWeight: 800,
    letterSpacing: "-0.5px"
  },
  navMenu: {
    display: "flex",
    flexDirection: "column",
    gap: "8px",
    flex: 1
  },
  navItem: {
    display: "flex",
    alignItems: "center",
    gap: "14px",
    padding: "12px 16px",
    borderRadius: "12px",
    cursor: "pointer",
    fontSize: "0.95rem",
    fontWeight: 500,
    color: "var(--text-secondary)",
    transition: "all 0.2s ease"
  },
  navItemActive: {
    backgroundColor: "var(--primary-glow)",
    color: "var(--primary)",
    fontWeight: 700
  },
  sidebarFooter: {
    marginTop: "auto",
    display: "flex",
    flexDirection: "column",
    gap: "12px"
  },
  themeToggle: {
    display: "flex",
    alignItems: "center",
    gap: "14px",
    padding: "12px 16px",
    borderRadius: "12px",
    cursor: "pointer",
    fontSize: "0.95rem",
    color: "var(--text-secondary)",
    border: "1px dashed var(--border-light)"
  },
  logoutBtn: {
    display: "flex",
    alignItems: "center",
    gap: "14px",
    padding: "12px 16px",
    borderRadius: "12px",
    cursor: "pointer",
    fontSize: "0.95rem",
    fontWeight: 600,
    color: "var(--error)",
    backgroundColor: "rgba(229, 57, 53, 0.05)"
  },
  header: {
    display: "flex",
    justifyContent: "space-between",
    alignItems: "center",
    marginBottom: "40px"
  },
  headerGreeting: {
    fontSize: "2rem",
    fontWeight: 800,
    letterSpacing: "-0.5px"
  },
  headerMuted: {
    color: "var(--text-secondary)",
    fontSize: "0.9rem",
    marginTop: "4px"
  },
  headerInfo: {
    display: "flex",
    alignItems: "center",
    gap: "8px",
    fontSize: "0.85rem",
    color: "var(--text-secondary)",
    padding: "8px 16px",
    backgroundColor: "var(--bg-card)",
    borderRadius: "12px",
    border: "1px solid var(--border-light)"
  },
  dashboardStatCard: {
    flex: 1,
    padding: "24px",
    borderRadius: "20px",
    display: "flex",
    alignItems: "center",
    gap: "18px",
    color: "#ffffff"
  },
  statVal: {
    fontSize: "2rem",
    fontWeight: 800
  },
  statLabel: {
    fontSize: "0.8rem",
    opacity: 0.8
  },
  quickActionsContainer: {
    padding: "32px",
    borderRadius: "24px"
  },
  sectionTitle: {
    fontSize: "1.2rem",
    fontWeight: 700,
    marginBottom: "20px"
  },
  actionGrid: {
    display: "grid",
    gridTemplateColumns: "repeat(auto-fill, minmax(280px, 1fr))",
    gap: "20px"
  },
  actionCard: {
    padding: "24px",
    borderRadius: "16px",
    border: "1.5px solid var(--border-light)",
    cursor: "pointer",
    transition: "all 0.2s ease",
    display: "flex",
    flexDirection: "column",
    gap: "8px"
  },
  "actionCard:hover": {
    borderColor: "var(--primary)",
    transform: "translateY(-2px)"
  },
  formContainer: {
    display: "flex",
    justifyContent: "center",
    paddingTop: "12px"
  },
  formCard: {
    width: "100%",
    maxWidth: "700px",
    padding: "36px"
  },
  formCardTitle: {
    fontSize: "1.5rem",
    fontWeight: 800,
    marginBottom: "4px"
  },
  formCardSubtitle: {
    fontSize: "0.85rem",
    color: "var(--text-secondary)",
    marginBottom: "28px"
  },
  row: {
    display: "flex",
    gap: "16px"
  },
  textarea: {
    resize: "none"
  },
  submitBtn: {
    marginTop: "16px"
  },
  successAlert: {
    backgroundColor: "rgba(67, 160, 71, 0.08)",
    border: "1px solid rgba(67, 160, 71, 0.2)",
    color: "var(--success)",
    padding: "14px 18px",
    borderRadius: "12px",
    fontSize: "0.9rem",
    fontWeight: 500,
    marginBottom: "24px"
  },
  annList: {
    display: "flex",
    flexDirection: "column",
    gap: "16px",
    marginTop: "24px"
  },
  manageCard: {
    padding: "24px"
  },
  manageCardHeader: {
    display: "flex",
    alignItems: "center",
    gap: "8px",
    marginBottom: "12px"
  },
  levelBadge: {
    padding: "4px 10px",
    backgroundColor: "rgba(0, 0, 0, 0.04)",
    color: "var(--text-secondary)",
    borderRadius: "8px",
    fontSize: "0.75rem",
    fontWeight: 600
  },
  annTime: {
    marginLeft: "auto",
    fontSize: "0.8rem",
    color: "var(--text-muted)"
  },
  manageCardTitle: {
    fontSize: "1.1rem",
    fontWeight: 700,
    marginBottom: "8px"
  },
  manageCardText: {
    fontSize: "0.95rem",
    color: "var(--text-secondary)",
    marginBottom: "16px"
  },
  manageCardFooter: {
    display: "flex",
    justifyContent: "space-between",
    alignItems: "center",
    borderTop: "1px solid var(--border-light)",
    paddingTop: "14px",
    marginTop: "8px"
  },
  readReceipts: {
    display: "flex",
    alignItems: "center",
    gap: "6px",
    fontSize: "0.85rem",
    color: "var(--text-secondary)"
  },
  deleteBtn: {
    display: "inline-flex",
    alignItems: "center",
    gap: "6px",
    border: "none",
    background: "rgba(229, 57, 53, 0.08)",
    color: "var(--error)",
    padding: "8px 14px",
    borderRadius: "8px",
    cursor: "pointer",
    fontSize: "0.85rem",
    fontWeight: 600,
    transition: "all 0.2s"
  },
  centerLoading: {
    padding: "60px",
    textAlign: "center",
    color: "var(--text-muted)"
  },
  emptyContainer: {
    padding: "48px",
    textAlign: "center",
    color: "var(--text-muted)",
    fontSize: "0.95rem"
  },
  profileContainer: {
    display: "flex",
    justifyContent: "center",
    paddingTop: "24px"
  },
  profileCard: {
    width: "100%",
    maxWidth: "600px",
    padding: "40px"
  },
  profileHeader: {
    display: "flex",
    flexDirection: "column",
    alignItems: "center",
    marginBottom: "32px"
  },
  profileAvatar: {
    width: "96px",
    height: "96px",
    borderRadius: "50%",
    background: "linear-gradient(135deg, #1a73e8, #00bcd4)",
    display: "flex",
    alignItems: "center",
    justifyContent: "center",
    border: "4px solid #fff",
    boxShadow: "var(--shadow-md)"
  },
  profileName: {
    fontSize: "1.5rem",
    fontWeight: 800,
    marginTop: "16px"
  },
  profileEmail: {
    fontSize: "0.9rem",
    color: "var(--text-secondary)",
    marginTop: "2px"
  },
  profileBadge: {
    marginTop: "12px",
    padding: "4px 12px",
    backgroundColor: "var(--primary)",
    color: "#fff",
    fontWeight: 700,
    fontSize: "0.75rem",
    borderRadius: "20px"
  },
  profileInfoList: {
    display: "flex",
    flexDirection: "column",
    gap: "16px"
  },
  profileInfoItem: {
    display: "flex",
    justifyContent: "space-between",
    alignItems: "center",
    paddingBottom: "12px",
    borderBottom: "1px solid var(--border-light)"
  },
  infoLabel: {
    fontSize: "0.9rem",
    color: "var(--text-secondary)",
    fontWeight: 500
  },
  infoValue: {
    fontSize: "0.95rem",
    fontWeight: 600
  },
  profileCoursesList: {
    display: "flex",
    flexWrap: "wrap",
    gap: "6px",
    justifyContent: "flex-end",
    maxWidth: "60%"
  },
  profileCourseBadge: {
    padding: "4px 8px",
    backgroundColor: "var(--primary-glow)",
    color: "var(--primary)",
    borderRadius: "6px",
    fontSize: "0.75rem",
    fontWeight: 600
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
