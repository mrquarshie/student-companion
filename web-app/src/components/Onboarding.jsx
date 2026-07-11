import React, { useState } from "react";
import { db } from "../firebase";
import { doc, updateDoc } from "firebase/firestore";
import { BookOpen, GraduationCap, Layers, Save, Check, ChevronRight, Building2 } from "lucide-react";
import { cuFaculties, programmesForFaculty, coursesForProgramme } from "../data/cuData";

const levels = ["100 Level", "200 Level", "300 Level", "400 Level"];

export default function Onboarding({ user, onComplete }) {
  const [step, setStep] = useState(1); // 1 = faculty/programme/level, 2 = courses

  const [selectedFaculty, setSelectedFaculty] = useState(cuFaculties[0].name);
  const [selectedProgramme, setSelectedProgramme] = useState(
    cuFaculties[0].programmes[0].name
  );
  const [level, setLevel] = useState("100 Level");
  const [selectedCourses, setSelectedCourses] = useState([]); // no pre-selection
  const [saving, setSaving] = useState(false);

  // Dynamically derive programmes and courses from selections
  const availableProgrammes = programmesForFaculty(selectedFaculty);
  const availableCourses = coursesForProgramme(selectedProgramme);

  const handleFacultyChange = (e) => {
    const faculty = e.target.value;
    setSelectedFaculty(faculty);
    const progs = programmesForFaculty(faculty);
    setSelectedProgramme(progs.length > 0 ? progs[0].name : "");
    setSelectedCourses([]);
  };

  const handleProgrammeChange = (e) => {
    setSelectedProgramme(e.target.value);
    setSelectedCourses([]);
  };

  const handleToggleCourse = (courseName) => {
    setSelectedCourses((prev) =>
      prev.includes(courseName)
        ? prev.filter((c) => c !== courseName)
        : [...prev, courseName]
    );
  };

  const handleSave = async () => {
    if (selectedCourses.length === 0) {
      alert("Please select at least one course to continue.");
      return;
    }
    setSaving(true);
    try {
      const userRef = doc(db, "users", user.uid);
      await updateDoc(userRef, {
        level,
        faculty: selectedFaculty,
        programme: selectedProgramme,
        courses: selectedCourses,
      });
      onComplete({
        ...user,
        level,
        faculty: selectedFaculty,
        programme: selectedProgramme,
        courses: selectedCourses,
      });
    } catch (err) {
      console.error("Failed to save onboarding details:", err);
      alert("Error saving details. Please try again.");
    } finally {
      setSaving(false);
    }
  };

  return (
    <div style={styles.container} className="fade-in">
      <div style={styles.card} className="glass">

        {/* Progress steps */}
        <div style={styles.progressRow}>
          <div style={styles.progressStep}>
            <div style={{
              ...styles.stepCircle,
              background: "var(--primary)",
              color: "#fff"
            }}>
              {step > 1 ? <Check size={14} /> : "1"}
            </div>
            <span style={{ ...styles.stepLabel, color: "var(--primary)", fontWeight: 700 }}>
              Programme
            </span>
          </div>
          <div style={{
            ...styles.progressLine,
            background: step > 1 ? "var(--primary)" : "var(--border-light)"
          }} />
          <div style={styles.progressStep}>
            <div style={{
              ...styles.stepCircle,
              background: step === 2 ? "var(--primary)" : "var(--border-light)",
              color: step === 2 ? "#fff" : "var(--text-muted)"
            }}>
              2
            </div>
            <span style={{
              ...styles.stepLabel,
              color: step === 2 ? "var(--primary)" : "var(--text-muted)",
              fontWeight: step === 2 ? 700 : 400
            }}>
              Courses
            </span>
          </div>
        </div>

        {step === 1 ? (
          <>
            <h2 style={styles.title}>Tell us about yourself</h2>
            <p style={styles.subtitle}>
              Select your school and programme at <strong>Central University, Ghana</strong>.
            </p>

            {/* Faculty / School */}
            <div className="form-group" style={styles.formGroup}>
              <label className="form-label">
                <Building2 size={14} style={styles.labelIcon} />
                <span>School / Faculty</span>
              </label>
              <select
                value={selectedFaculty}
                onChange={handleFacultyChange}
                className="form-input"
                style={styles.select}
              >
                {cuFaculties.map((f) => (
                  <option key={f.name} value={f.name}>
                    {f.name}
                  </option>
                ))}
              </select>
            </div>

            {/* Programme */}
            <div className="form-group" style={styles.formGroup}>
              <label className="form-label">
                <GraduationCap size={14} style={styles.labelIcon} />
                <span>Programme of Study</span>
              </label>
              <select
                value={selectedProgramme}
                onChange={handleProgrammeChange}
                className="form-input"
                style={styles.select}
              >
                {availableProgrammes.map((p) => (
                  <option key={p.name} value={p.name}>
                    {p.name}
                  </option>
                ))}
              </select>
            </div>

            {/* Academic Level */}
            <div className="form-group" style={styles.formGroup}>
              <label className="form-label">
                <Layers size={14} style={styles.labelIcon} />
                <span>Academic Level</span>
              </label>
              <select
                value={level}
                onChange={(e) => setLevel(e.target.value)}
                className="form-input"
                style={styles.select}
              >
                {levels.map((lvl) => (
                  <option key={lvl} value={lvl}>
                    {lvl}
                  </option>
                ))}
              </select>
            </div>

            <button
              onClick={() => setStep(2)}
              className="btn btn-primary"
              style={styles.saveBtn}
            >
              <span>NEXT: SELECT COURSES</span>
              <ChevronRight size={18} />
            </button>
          </>
        ) : (
          <>
            <div style={styles.step2Header}>
              <button
                onClick={() => setStep(1)}
                style={styles.backBtn}
              >
                ← Back
              </button>
              <div>
                <h2 style={styles.title}>Select Your Courses</h2>
                <div style={styles.programmeBadge}>{selectedProgramme}</div>
              </div>
            </div>

            <p style={styles.subtitle}>
              Tap the courses you are <strong>currently enrolled in</strong>. You will only receive notifications for selected courses.
            </p>

            <div style={styles.sectionHeader}>
              <label className="form-label">
                <BookOpen size={14} style={styles.labelIcon} />
                <span>Available Courses ({availableCourses.length})</span>
              </label>
              {selectedCourses.length > 0 && (
                <span style={styles.selectedCount}>
                  {selectedCourses.length} selected
                </span>
              )}
            </div>

            <div className="course-grid">
              {availableCourses.map((c) => {
                const isSelected = selectedCourses.includes(c.name);
                return (
                  <div
                    key={c.name}
                    className={`course-card ${isSelected ? "selected" : ""}`}
                    onClick={() => handleToggleCourse(c.name)}
                  >
                    <div style={styles.courseAvatar}>{c.code}</div>
                    <span className="course-name" style={styles.courseName}>
                      {c.name}
                    </span>
                    <div className="course-checkbox">
                      <Check size={12} />
                    </div>
                  </div>
                );
              })}
            </div>

            <button
              onClick={handleSave}
              className="btn btn-primary"
              style={styles.saveBtn}
              disabled={saving || selectedCourses.length === 0}
            >
              {saving ? (
                <div style={styles.spinner} />
              ) : (
                <>
                  <Save size={18} />
                  <span>
                    {selectedCourses.length === 0
                      ? "SELECT AT LEAST ONE COURSE"
                      : `SAVE & CONTINUE (${selectedCourses.length} selected)`}
                  </span>
                </>
              )}
            </button>
          </>
        )}
      </div>
    </div>
  );
}

const styles = {
  container: {
    display: "flex",
    alignItems: "center",
    justifyContent: "center",
    minHeight: "100vh",
    padding: "40px 20px",
    background: "linear-gradient(135deg, #f0f4ff 0%, #ffffff 100%)",
  },
  card: {
    width: "100%",
    maxWidth: "700px",
    padding: "40px",
  },
  progressRow: {
    display: "flex",
    alignItems: "center",
    marginBottom: "36px",
  },
  progressStep: {
    display: "flex",
    flexDirection: "column",
    alignItems: "center",
    gap: "6px",
  },
  stepCircle: {
    width: "32px",
    height: "32px",
    borderRadius: "50%",
    display: "flex",
    alignItems: "center",
    justifyContent: "center",
    fontSize: "0.85rem",
    fontWeight: 700,
  },
  stepLabel: {
    fontSize: "0.75rem",
    whiteSpace: "nowrap",
  },
  progressLine: {
    flex: 1,
    height: "2px",
    margin: "0 12px",
    marginBottom: "22px",
    transition: "background 0.3s",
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
    marginBottom: "28px",
    lineHeight: 1.6,
  },
  formGroup: {
    marginBottom: "20px",
  },
  labelIcon: {
    marginRight: "6px",
    verticalAlign: "middle",
    color: "var(--primary)",
  },
  select: {
    cursor: "pointer",
  },
  sectionHeader: {
    display: "flex",
    justifyContent: "space-between",
    alignItems: "center",
    marginBottom: "12px",
  },
  selectedCount: {
    fontSize: "0.8rem",
    fontWeight: 700,
    color: "var(--primary)",
    backgroundColor: "var(--primary-glow)",
    padding: "3px 10px",
    borderRadius: "20px",
  },
  courseAvatar: {
    width: "36px",
    height: "36px",
    minWidth: "36px",
    borderRadius: "10px",
    background: "rgba(26, 115, 232, 0.08)",
    color: "var(--primary)",
    display: "flex",
    alignItems: "center",
    justifyContent: "center",
    fontSize: "0.7rem",
    fontWeight: 700,
  },
  courseName: {
    fontSize: "0.85rem",
    color: "var(--text-primary)",
    flex: 1,
  },
  saveBtn: {
    marginTop: "28px",
    display: "flex",
    alignItems: "center",
    gap: "8px",
    justifyContent: "center",
  },
  spinner: {
    width: "20px",
    height: "20px",
    borderRadius: "50%",
    border: "2.5px solid rgba(255, 255, 255, 0.3)",
    borderTopColor: "#ffffff",
    animation: "spin 0.8s linear infinite",
  },
  step2Header: {
    marginBottom: "8px",
  },
  backBtn: {
    background: "none",
    border: "none",
    color: "var(--primary)",
    cursor: "pointer",
    fontSize: "0.9rem",
    fontWeight: 600,
    marginBottom: "12px",
    padding: 0,
  },
  programmeBadge: {
    display: "inline-block",
    marginTop: "6px",
    padding: "4px 12px",
    backgroundColor: "var(--primary-glow)",
    color: "var(--primary)",
    borderRadius: "20px",
    fontSize: "0.8rem",
    fontWeight: 700,
  },
};
