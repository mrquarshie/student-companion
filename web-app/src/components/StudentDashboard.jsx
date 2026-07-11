import React, { useState, useEffect } from "react";
import { db } from "../firebase";
import { collection, query, where, orderBy, onSnapshot, doc, updateDoc } from "firebase/firestore";
import { 
  Home, Megaphone, ClipboardList, User, LogOut, BookOpen, Clock, 
  CheckCircle, Shield, Award, Calendar, Bell, ChevronRight, Filter, Moon, Sun 
} from "lucide-react";

export default function StudentDashboard({ user, onLogout, toggleTheme, theme }) {
  const [activeTab, setActiveTab] = useState("dashboard");
  const [announcements, setAnnouncements] = useState([]);
  const [loading, setLoading] = useState(true);
  const [selectedAnnouncement, setSelectedAnnouncement] = useState(null);
  
  // Local Assignments mock tracker state, with status update persistence
  const [assignments, setAssignments] = useState([
    { id: "1", title: "Assignment 2", course: "Data Structures", dueDate: "2026-07-03T23:59:00Z", status: "upcoming", description: "Implement a Binary Search Tree with insert, delete, and search operations." },
    { id: "2", title: "Assignment 2", course: "Database Systems", dueDate: "2026-07-05T23:59:00Z", status: "upcoming", description: "Design an ER diagram and normalize it to 3NF for a hospital management system." },
    { id: "3", title: "Project Proposal", course: "Web Development", dueDate: "2026-07-12T23:59:00Z", status: "upcoming", description: "Submit a 2-page project proposal for your final web application project." },
    { id: "4", title: "Problem Set 3", course: "Discrete Mathematics", dueDate: "2026-06-27T23:59:00Z", status: "submitted", description: "Solve problems on graph theory and Boolean algebra." },
    { id: "5", title: "Lab Report 1", course: "Computer Organization", dueDate: "2026-06-20T23:59:00Z", status: "completed", description: "Write a report on the assembly language exercises from Lab 1." }
  ]);

  const [assignmentTab, setAssignmentTab] = useState("upcoming");
  const [announcementFilter, setAnnouncementFilter] = useState("all");

  // Stream announcements from Firestore
  useEffect(() => {
    if (user.courses.length === 0) {
      setAnnouncements([]);
      setLoading(false);
      return;
    }

    const q = query(
      collection(db, "announcements"),
      where("course", "in", user.courses),
      orderBy("postedAt", "desc")
    );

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
  }, [user.courses]);

  // Mark announcement as read in Firestore
  const handleMarkRead = async (ann) => {
    setSelectedAnnouncement(ann);
    if (!ann.readByStudents?.includes(user.uid)) {
      try {
        const annRef = doc(db, "announcements", ann.id);
        const reads = ann.readByStudents || [];
        await updateDoc(annRef, {
          readByStudents: [...reads, user.uid]
        });
      } catch (err) {
        console.error("Failed to mark read:", err);
      }
    }
  };

  const handleSubmitAssignment = (id) => {
    setAssignments(prev =>
      prev.map(a => a.id === id ? { ...a, status: "submitted" } : a)
    );
  };

  // Stats
  const unreadAnnouncements = announcements.filter(a => !a.readByStudents?.includes(user.uid));
  const upcomingAssignments = assignments.filter(a => a.status === "upcoming" && user.courses.includes(a.course));
  const latestAnnouncement = announcements.length > 0 ? announcements[0] : null;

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
            style={{...styles.navItem, ...(activeTab === "announcements" ? styles.navItemActive : {})}}
            onClick={() => setActiveTab("announcements")}
          >
            <div style={styles.navIconWrapper}>
              <Bell size={18} />
              {unreadAnnouncements.length > 0 && (
                <span className="notification-badge" style={styles.sidebarBadge}>
                  {unreadAnnouncements.length}
                </span>
              )}
            </div>
            <span>Announcements</span>
          </div>

          <div 
            style={{...styles.navItem, ...(activeTab === "assignments" ? styles.navItemActive : {})}}
            onClick={() => setActiveTab("assignments")}
          >
            <div style={styles.navIconWrapper}>
              <ClipboardList size={18} />
              {upcomingAssignments.length > 0 && (
                <span className="notification-badge" style={styles.sidebarBadge}>
                  {upcomingAssignments.length}
                </span>
              )}
            </div>
            <span>Assignments</span>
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
                <h1 style={styles.headerGreeting}>Hello, {user.name.split(" ")[0]} 👋</h1>
                <p style={styles.headerMuted}>{user.level} • {user.programme}</p>
              </div>
              <div style={styles.headerInfo}>
                <Calendar size={18} />
                <span>{new Date().toLocaleDateString("en-US", { weekday: 'long', month: 'short', day: 'numeric' })}</span>
              </div>
            </header>

            {/* Dashboard Welcome Stats */}
            <div className="stats-container">
              <div style={{ ...styles.dashboardStatCard, background: "linear-gradient(135deg, #1a73e8, #00bcd4)" }}>
                <div style={styles.statIconWrapper}>
                  <Bell size={24} color="#fff" />
                </div>
                <div>
                  <h3 style={styles.statVal}>{unreadAnnouncements.length}</h3>
                  <p style={styles.statLabel}>Unread Announcements</p>
                </div>
              </div>

              <div style={{ ...styles.dashboardStatCard, background: "linear-gradient(135deg, #ff6b35, #ffb300)" }}>
                <div style={styles.statIconWrapper}>
                  <Clock size={24} color="#fff" />
                </div>
                <div>
                  <h3 style={styles.statVal}>{upcomingAssignments.length}</h3>
                  <p style={styles.statLabel}>Upcoming Assignments</p>
                </div>
              </div>
            </div>

            {/* Main Sections */}
            <div className="dashboard-grid">
              {/* Latest Announcement Column */}
              <div>
                <div style={styles.sectionHeader}>
                  <h2 style={styles.sectionTitle}>Latest Announcement</h2>
                </div>
                {loading ? (
                  <div className="glass" style={styles.emptyContainer}>Loading announcements...</div>
                ) : latestAnnouncement ? (
                  <div 
                    className="glass" 
                    style={{
                      ...styles.announcementHighlight,
                      borderColor: !latestAnnouncement.readByStudents?.includes(user.uid) ? "var(--primary)" : "var(--border-light)"
                    }}
                    onClick={() => handleMarkRead(latestAnnouncement)}
                  >
                    <div style={styles.badgeRow}>
                      <span style={styles.courseBadge}>{latestAnnouncement.course}</span>
                      {!latestAnnouncement.readByStudents?.includes(user.uid) && (
                        <span style={styles.newIndicator}>New</span>
                      )}
                    </div>
                    <h3 style={styles.annTitle}>{latestAnnouncement.title}</h3>
                    <p style={styles.annBody}>{latestAnnouncement.message}</p>
                    <div style={styles.annFooter}>
                      <span>Posted by {latestAnnouncement.postedBy}</span>
                      <span>•</span>
                      <span>{new Date(latestAnnouncement.postedAt).toLocaleString()}</span>
                    </div>
                  </div>
                ) : (
                  <div className="glass" style={styles.emptyContainer}>
                    <p>No announcements yet! 📢</p>
                  </div>
                )}
              </div>

              {/* Deadlines Column */}
              <div>
                <h2 style={styles.sectionTitle}>Nearest Deadlines</h2>
                <div style={styles.deadlinesList}>
                  {upcomingAssignments.slice(0, 3).map(assign => {
                    const daysLeft = Math.ceil((new Date(assign.dueDate) - new Date()) / (1000 * 60 * 60 * 24));
                    return (
                      <div key={assign.id} className="glass" style={styles.deadlineCard}>
                        <div style={styles.deadlineIndicator} />
                        <div style={{ flex: 1 }}>
                          <h4 style={styles.deadlineTitle}>{assign.title}</h4>
                          <span style={styles.deadlineCourse}>{assign.course}</span>
                        </div>
                        <span style={styles.deadlineDays}>
                          {daysLeft <= 0 ? "Due Today" : `${daysLeft}d left`}
                        </span>
                      </div>
                    );
                  })}
                  {upcomingAssignments.length === 0 && (
                    <div className="glass" style={styles.emptyMiniContainer}>
                      All caught up! 🎉
                    </div>
                  )}
                </div>
              </div>
            </div>
          </div>
        )}

        {/* Tab: Announcements */}
        {activeTab === "announcements" && (
          <div className="fade-in">
            <header style={styles.header}>
              <div>
                <h1 style={styles.pageTitle}>Announcements</h1>
                <p style={styles.headerMuted}>Stay updated with your courses</p>
              </div>
              <div style={styles.tabFilters}>
                <button 
                  style={{...styles.filterBtn, ...(announcementFilter === "all" ? styles.filterBtnActive : {})}}
                  onClick={() => setAnnouncementFilter("all")}
                >
                  All
                </button>
                <button 
                  style={{...styles.filterBtn, ...(announcementFilter === "unread" ? styles.filterBtnActive : {})}}
                  onClick={() => setAnnouncementFilter("unread")}
                >
                  Unread ({unreadAnnouncements.length})
                </button>
              </div>
            </header>

            {loading ? (
              <div style={styles.centerLoading}>Loading real-time announcements...</div>
            ) : (
              <div style={styles.annList}>
                {announcements
                  .filter(a => announcementFilter === "all" || !a.readByStudents?.includes(user.uid))
                  .map(ann => (
                    <div 
                      key={ann.id}
                      className="glass"
                      style={{
                        ...styles.annCard,
                        backgroundColor: ann.readByStudents?.includes(user.uid) ? "var(--bg-card)" : "rgba(26, 115, 232, 0.04)",
                        borderColor: ann.readByStudents?.includes(user.uid) ? "var(--border-light)" : "var(--primary)"
                      }}
                      onClick={() => handleMarkRead(ann)}
                    >
                      <div style={styles.annCardHeader}>
                        <span style={styles.courseBadge}>{ann.course}</span>
                        {!ann.readByStudents?.includes(user.uid) && <span style={styles.newLabel}>Unread</span>}
                        <span style={styles.annTime}>{new Date(ann.postedAt).toLocaleString()}</span>
                      </div>
                      <h3 style={styles.annCardTitle}>{ann.title}</h3>
                      <p style={styles.annCardText}>{ann.message}</p>
                      <div style={styles.annCardFooter}>
                        Posted by <strong>{ann.postedBy}</strong>
                      </div>
                    </div>
                  ))}
                {announcements.length === 0 && (
                  <div className="glass" style={styles.emptyContainer}>
                    No announcements matching your registered courses.
                  </div>
                )}
              </div>
            )}
          </div>
        )}

        {/* Tab: Assignments */}
        {activeTab === "assignments" && (
          <div className="fade-in">
            <header style={styles.header}>
              <div>
                <h1 style={styles.pageTitle}>Course Assignments</h1>
                <p style={styles.headerMuted}>Track deadlines and submissions</p>
              </div>
              <div style={styles.tabFilters}>
                <button 
                  style={{...styles.filterBtn, ...(assignmentTab === "upcoming" ? styles.filterBtnActive : {})}}
                  onClick={() => setAssignmentTab("upcoming")}
                >
                  Upcoming
                </button>
                <button 
                  style={{...styles.filterBtn, ...(assignmentTab === "submitted" ? styles.filterBtnActive : {})}}
                  onClick={() => setAssignmentTab("submitted")}
                >
                  Submitted
                </button>
                <button 
                  style={{...styles.filterBtn, ...(assignmentTab === "completed" ? styles.filterBtnActive : {})}}
                  onClick={() => setAssignmentTab("completed")}
                >
                  Completed
                </button>
              </div>
            </header>

            <div style={styles.assignmentList}>
              {assignments
                .filter(a => a.status === assignmentTab && user.courses.includes(a.course))
                .map(assign => (
                  <div key={assign.id} className="glass" style={styles.assignmentCard}>
                    <div style={styles.assignHeader}>
                      <span style={styles.courseBadge}>{assign.course}</span>
                      <span style={styles.assignDate}>Due: {new Date(assign.dueDate).toLocaleDateString()}</span>
                    </div>
                    <h3 style={styles.assignTitle}>{assign.title}</h3>
                    <p style={styles.assignDesc}>{assign.description}</p>
                    
                    {assign.status === "upcoming" && (
                      <button 
                        className="btn btn-primary" 
                        style={styles.submitAssignBtn}
                        onClick={() => handleSubmitAssignment(assign.id)}
                      >
                        Submit Assignment
                      </button>
                    )}

                    {assign.status === "submitted" && (
                      <div style={styles.submittedBadge}>
                        <CheckCircle size={16} />
                        <span>Submitted (Awaiting Grading)</span>
                      </div>
                    )}

                    {assign.status === "completed" && (
                      <div style={styles.completedBadge}>
                        <CheckCircle size={16} />
                        <span>Graded & Closed</span>
                      </div>
                    )}
                  </div>
                ))}
              {assignments.filter(a => a.status === assignmentTab && user.courses.includes(a.course)).length === 0 && (
                <div className="glass" style={styles.emptyContainer}>
                  No assignments in this category.
                </div>
              )}
            </div>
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
                <div style={styles.profileBadge}>{user.role.toUpperCase()}</div>
              </div>

              <div style={styles.profileInfoList}>
                <div style={styles.profileInfoItem}>
                  <span style={styles.infoLabel}>Academic Level</span>
                  <span style={styles.infoValue}>{user.level}</span>
                </div>
                <div style={styles.profileInfoItem}>
                  <span style={styles.infoLabel}>Programme of Study</span>
                  <span style={styles.infoValue}>{user.programme}</span>
                </div>
                <div style={styles.profileInfoItem}>
                  <span style={styles.infoLabel}>Registered Courses</span>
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

      {/* Announcement Detail Bottom Sheet / Modal */}
      {selectedAnnouncement && (
        <div style={styles.modalOverlay} onClick={() => setSelectedAnnouncement(null)}>
          <div style={styles.modalContent} className="glass fade-in" onClick={e => e.stopPropagation()}>
            <div style={styles.modalHeader}>
              <span style={styles.courseBadge}>{selectedAnnouncement.course}</span>
              <button style={styles.closeBtn} onClick={() => setSelectedAnnouncement(null)}>✕</button>
            </div>
            <h2 style={styles.modalTitle}>{selectedAnnouncement.title}</h2>
            <p style={styles.modalMeta}>
              Posted by <strong>{selectedAnnouncement.postedBy}</strong> • {new Date(selectedAnnouncement.postedAt).toLocaleString()}
            </p>
            <div style={styles.modalDivider} />
            <p style={styles.modalText}>{selectedAnnouncement.message}</p>
          </div>
        </div>
      )}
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
  navIconWrapper: {
    position: "relative",
    display: "flex",
    alignItems: "center"
  },
  sidebarBadge: {
    top: "-4px",
    right: "-12px",
    fontSize: "0.6rem",
    padding: "1px 4px"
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
  sectionHeader: {
    display: "flex",
    justifyContent: "space-between",
    alignItems: "center",
    marginBottom: "16px"
  },
  sectionTitle: {
    fontSize: "1.2rem",
    fontWeight: 700
  },
  announcementHighlight: {
    padding: "24px",
    cursor: "pointer",
    borderWidth: "1.5px"
  },
  badgeRow: {
    display: "flex",
    gap: "8px",
    marginBottom: "12px"
  },
  courseBadge: {
    padding: "4px 10px",
    backgroundColor: "var(--primary-glow)",
    color: "var(--primary)",
    borderRadius: "8px",
    fontSize: "0.75rem",
    fontWeight: 700
  },
  newIndicator: {
    padding: "4px 10px",
    backgroundColor: "var(--yellow)",
    color: "#000",
    borderRadius: "8px",
    fontSize: "0.75rem",
    fontWeight: 700
  },
  annTitle: {
    fontSize: "1.2rem",
    fontWeight: 800,
    marginBottom: "8px"
  },
  annBody: {
    fontSize: "0.95rem",
    color: "var(--text-secondary)",
    marginBottom: "16px",
    display: "-webkit-box",
    WebkitLineClamp: 3,
    WebkitBoxOrient: "vertical",
    overflow: "hidden"
  },
  annFooter: {
    display: "flex",
    gap: "8px",
    fontSize: "0.8rem",
    color: "var(--text-muted)"
  },
  deadlinesList: {
    display: "flex",
    flexDirection: "column",
    gap: "12px"
  },
  deadlineCard: {
    padding: "16px",
    display: "flex",
    alignItems: "center",
    gap: "14px"
  },
  deadlineIndicator: {
    width: "4px",
    height: "36px",
    backgroundColor: "var(--tertiary)",
    borderRadius: "4px"
  },
  deadlineTitle: {
    fontSize: "0.9rem",
    fontWeight: 700
  },
  deadlineCourse: {
    fontSize: "0.75rem",
    color: "var(--text-muted)"
  },
  deadlineDays: {
    padding: "4px 8px",
    backgroundColor: "rgba(255, 107, 53, 0.1)",
    color: "var(--tertiary)",
    borderRadius: "6px",
    fontSize: "0.75rem",
    fontWeight: 700
  },
  emptyContainer: {
    padding: "48px",
    textAlign: "center",
    color: "var(--text-muted)",
    fontSize: "0.95rem"
  },
  emptyMiniContainer: {
    padding: "24px",
    textAlign: "center",
    color: "var(--text-muted)",
    fontSize: "0.85rem"
  },
  pageTitle: {
    fontSize: "2rem",
    fontWeight: 800
  },
  tabFilters: {
    display: "flex",
    gap: "8px"
  },
  filterBtn: {
    padding: "8px 16px",
    backgroundColor: "transparent",
    border: "1px solid var(--border-light)",
    color: "var(--text-secondary)",
    borderRadius: "10px",
    fontWeight: 600,
    cursor: "pointer",
    fontSize: "0.85rem",
    transition: "all 0.2s"
  },
  filterBtnActive: {
    backgroundColor: "var(--primary)",
    borderColor: "var(--primary)",
    color: "#fff"
  },
  annList: {
    display: "flex",
    flexDirection: "column",
    gap: "16px",
    marginTop: "24px"
  },
  annCard: {
    padding: "24px",
    cursor: "pointer",
    borderWidth: "1.5px"
  },
  annCardHeader: {
    display: "flex",
    alignItems: "center",
    gap: "10px",
    marginBottom: "12px"
  },
  newLabel: {
    backgroundColor: "var(--primary)",
    color: "#fff",
    fontSize: "0.65rem",
    fontWeight: 700,
    padding: "2px 6px",
    borderRadius: "4px"
  },
  annTime: {
    marginLeft: "auto",
    fontSize: "0.8rem",
    color: "var(--text-muted)"
  },
  annCardTitle: {
    fontSize: "1.1rem",
    fontWeight: 700,
    marginBottom: "8px"
  },
  annCardText: {
    fontSize: "0.95rem",
    color: "var(--text-secondary)",
    marginBottom: "12px"
  },
  annCardFooter: {
    fontSize: "0.8rem",
    color: "var(--text-secondary)"
  },
  centerLoading: {
    padding: "60px",
    textAlign: "center",
    color: "var(--text-muted)"
  },
  assignmentList: {
    display: "grid",
    gridTemplateColumns: "1fr",
    gap: "16px",
    marginTop: "24px"
  },
  assignmentCard: {
    padding: "24px"
  },
  assignHeader: {
    display: "flex",
    justifyContent: "space-between",
    marginBottom: "12px"
  },
  assignDate: {
    fontSize: "0.8rem",
    color: "var(--text-muted)"
  },
  assignTitle: {
    fontSize: "1.1rem",
    fontWeight: 700,
    marginBottom: "8px"
  },
  assignDesc: {
    fontSize: "0.95rem",
    color: "var(--text-secondary)",
    marginBottom: "20px"
  },
  submitAssignBtn: {
    width: "auto"
  },
  submittedBadge: {
    display: "inline-flex",
    alignItems: "center",
    gap: "6px",
    color: "var(--primary)",
    fontSize: "0.85rem",
    fontWeight: 600,
    padding: "6px 12px",
    backgroundColor: "var(--primary-glow)",
    borderRadius: "8px"
  },
  completedBadge: {
    display: "inline-flex",
    alignItems: "center",
    gap: "6px",
    color: "var(--success)",
    fontSize: "0.85rem",
    fontWeight: 600,
    padding: "6px 12px",
    backgroundColor: "rgba(67, 160, 71, 0.1)",
    borderRadius: "8px"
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
    backgroundColor: "var(--yellow)",
    color: "#000",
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
  modalOverlay: {
    position: "fixed",
    top: 0,
    left: 0,
    right: 0,
    bottom: 0,
    backgroundColor: "rgba(0, 0, 0, 0.4)",
    display: "flex",
    alignItems: "center",
    justifyContent: "center",
    zIndex: 1000,
    padding: "20px"
  },
  modalContent: {
    width: "100%",
    maxWidth: "600px",
    padding: "32px",
    borderRadius: "24px"
  },
  modalHeader: {
    display: "flex",
    justifyContent: "space-between",
    alignItems: "center",
    marginBottom: "16px"
  },
  closeBtn: {
    background: "transparent",
    border: "none",
    fontSize: "1.25rem",
    cursor: "pointer",
    color: "var(--text-secondary)"
  },
  modalTitle: {
    fontSize: "1.4rem",
    fontWeight: 800,
    marginBottom: "8px"
  },
  modalMeta: {
    fontSize: "0.8rem",
    color: "var(--text-secondary)"
  },
  modalDivider: {
    height: "1px",
    backgroundColor: "var(--border-light)",
    margin: "16px 0"
  },
  modalText: {
    fontSize: "1rem",
    color: "var(--text-primary)",
    lineHeight: "1.6"
  }
};
