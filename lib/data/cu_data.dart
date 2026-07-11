/// Central University Ghana — Official Academic Catalogue
/// Faculty → Programme → Courses mapping
/// Used for onboarding (students pick faculty → programme → courses)
/// and for lecturers when targeting announcements.

class CUFaculty {
  final String name;
  final List<CUProgramme> programmes;
  const CUFaculty({required this.name, required this.programmes});
}

class CUProgramme {
  final String name;
  final List<CUCourse> courses;
  const CUProgramme({required this.name, required this.courses});
}

class CUCourse {
  final String name;
  final String code;
  const CUCourse({required this.name, required this.code});
}

const List<CUFaculty> cuFaculties = [
  // ─── School of Engineering & Technology ─────────────────────────────
  CUFaculty(
    name: 'School of Engineering & Technology',
    programmes: [
      CUProgramme(
        name: 'BSc Computer Science',
        courses: [
          CUCourse(name: 'Introduction to Programming', code: 'CS101'),
          CUCourse(name: 'Data Structures & Algorithms', code: 'CS201'),
          CUCourse(name: 'Computer Organisation & Architecture', code: 'CS202'),
          CUCourse(name: 'Database Systems', code: 'CS203'),
          CUCourse(name: 'Operating Systems', code: 'CS301'),
          CUCourse(name: 'Computer Networks', code: 'CS302'),
          CUCourse(name: 'Software Engineering', code: 'CS303'),
          CUCourse(name: 'Artificial Intelligence', code: 'CS401'),
          CUCourse(name: 'Machine Learning', code: 'CS402'),
          CUCourse(name: 'Compiler Design', code: 'CS403'),
        ],
      ),
      CUProgramme(
        name: 'BSc Information Technology',
        courses: [
          CUCourse(name: 'Introduction to IT', code: 'IT101'),
          CUCourse(name: 'Web Development & Design', code: 'IT201'),
          CUCourse(name: 'Database Management Systems', code: 'IT202'),
          CUCourse(name: 'Mobile Application Development', code: 'IT203'),
          CUCourse(name: 'Systems Analysis & Design', code: 'IT301'),
          CUCourse(name: 'Cloud Computing & Enterprise Systems', code: 'IT302'),
          CUCourse(name: 'Cybersecurity & Network Security', code: 'IT303'),
          CUCourse(name: 'IT Project Management', code: 'IT304'),
          CUCourse(name: 'E-Commerce Systems', code: 'IT401'),
          CUCourse(name: 'Human-Computer Interaction', code: 'IT402'),
        ],
      ),
      CUProgramme(
        name: 'BSc Computer Science with Economics',
        courses: [
          CUCourse(name: 'Introduction to Programming', code: 'CSE101'),
          CUCourse(name: 'Data Structures & Algorithms', code: 'CSE201'),
          CUCourse(name: 'Principles of Economics', code: 'CSE202'),
          CUCourse(name: 'Database Systems', code: 'CSE203'),
          CUCourse(name: 'Econometrics', code: 'CSE301'),
          CUCourse(name: 'Software Engineering', code: 'CSE302'),
          CUCourse(name: 'Economic Policy Analysis', code: 'CSE303'),
          CUCourse(name: 'Business Intelligence & Analytics', code: 'CSE401'),
        ],
      ),
      CUProgramme(
        name: 'BSc IT with Economics',
        courses: [
          CUCourse(name: 'Introduction to IT', code: 'ITE101'),
          CUCourse(name: 'Web Development & Design', code: 'ITE201'),
          CUCourse(name: 'Principles of Economics', code: 'ITE202'),
          CUCourse(name: 'Database Management Systems', code: 'ITE203'),
          CUCourse(name: 'Micro & Macroeconomics', code: 'ITE301'),
          CUCourse(name: 'E-Commerce Systems', code: 'ITE302'),
          CUCourse(name: 'Digital Marketing', code: 'ITE303'),
          CUCourse(name: 'Financial Technology (FinTech)', code: 'ITE401'),
        ],
      ),
    ],
  ),

  // ─── Central Business School ──────────────────────────────────────────
  CUFaculty(
    name: 'Central Business School',
    programmes: [
      CUProgramme(
        name: 'BSc Accounting',
        courses: [
          CUCourse(name: 'Financial Accounting', code: 'ACC101'),
          CUCourse(name: 'Management Accounting', code: 'ACC201'),
          CUCourse(name: 'Cost Accounting', code: 'ACC202'),
          CUCourse(name: 'Taxation', code: 'ACC301'),
          CUCourse(name: 'Auditing & Assurance', code: 'ACC302'),
          CUCourse(name: 'Corporate Finance', code: 'ACC401'),
          CUCourse(name: 'Accounting Information Systems', code: 'ACC402'),
        ],
      ),
      CUProgramme(
        name: 'BSc Banking & Finance',
        courses: [
          CUCourse(name: 'Principles of Banking', code: 'BF101'),
          CUCourse(name: 'Financial Markets & Institutions', code: 'BF201'),
          CUCourse(name: 'Corporate Finance', code: 'BF202'),
          CUCourse(name: 'Investment Analysis', code: 'BF301'),
          CUCourse(name: 'Risk Management', code: 'BF302'),
          CUCourse(name: 'International Finance', code: 'BF401'),
          CUCourse(name: 'Financial Technology (FinTech)', code: 'BF402'),
        ],
      ),
      CUProgramme(
        name: 'BSc Human Resource Management',
        courses: [
          CUCourse(name: 'Principles of Management', code: 'HRM101'),
          CUCourse(name: 'Organisational Behaviour', code: 'HRM201'),
          CUCourse(name: 'Recruitment & Selection', code: 'HRM202'),
          CUCourse(name: 'Training & Development', code: 'HRM301'),
          CUCourse(name: 'Compensation & Benefits', code: 'HRM302'),
          CUCourse(name: 'Labour Law & Industrial Relations', code: 'HRM401'),
          CUCourse(name: 'Strategic HRM', code: 'HRM402'),
        ],
      ),
      CUProgramme(
        name: 'BSc Marketing',
        courses: [
          CUCourse(name: 'Principles of Marketing', code: 'MKT101'),
          CUCourse(name: 'Consumer Behaviour', code: 'MKT201'),
          CUCourse(name: 'Marketing Research', code: 'MKT202'),
          CUCourse(name: 'Digital Marketing', code: 'MKT301'),
          CUCourse(name: 'Brand Management', code: 'MKT302'),
          CUCourse(name: 'Advertising & Promotion', code: 'MKT401'),
          CUCourse(name: 'Strategic Marketing', code: 'MKT402'),
        ],
      ),
      CUProgramme(
        name: 'BSc Management & Public Administration',
        courses: [
          CUCourse(name: 'Principles of Management', code: 'MPA101'),
          CUCourse(name: 'Public Administration', code: 'MPA201'),
          CUCourse(name: 'Organisational Theory', code: 'MPA202'),
          CUCourse(name: 'Policy Analysis', code: 'MPA301'),
          CUCourse(name: 'Local Government Administration', code: 'MPA302'),
          CUCourse(name: 'Public Finance Management', code: 'MPA401'),
          CUCourse(name: 'Leadership & Governance', code: 'MPA402'),
        ],
      ),
      CUProgramme(
        name: 'BSc Agribusiness Management',
        courses: [
          CUCourse(name: 'Introduction to Agribusiness', code: 'AGR101'),
          CUCourse(name: 'Agricultural Economics', code: 'AGR201'),
          CUCourse(name: 'Farm Management', code: 'AGR202'),
          CUCourse(name: 'Agri-Marketing & Value Chains', code: 'AGR301'),
          CUCourse(name: 'Rural Finance & Credit', code: 'AGR302'),
          CUCourse(name: 'Food Security & Policy', code: 'AGR401'),
        ],
      ),
    ],
  ),

  // ─── Faculty of Arts & Social Sciences ───────────────────────────────
  CUFaculty(
    name: 'Faculty of Arts & Social Sciences',
    programmes: [
      CUProgramme(
        name: 'BA Communication Studies',
        courses: [
          CUCourse(name: 'Introduction to Communication', code: 'COM101'),
          CUCourse(name: 'Media Writing & Reporting', code: 'COM201'),
          CUCourse(name: 'Public Relations', code: 'COM202'),
          CUCourse(name: 'Broadcast Journalism', code: 'COM301'),
          CUCourse(name: 'Media Law & Ethics', code: 'COM302'),
          CUCourse(name: 'Digital Media & Society', code: 'COM401'),
        ],
      ),
      CUProgramme(
        name: 'BSc Economics',
        courses: [
          CUCourse(name: 'Principles of Economics', code: 'ECO101'),
          CUCourse(name: 'Microeconomics', code: 'ECO201'),
          CUCourse(name: 'Macroeconomics', code: 'ECO202'),
          CUCourse(name: 'Econometrics', code: 'ECO301'),
          CUCourse(name: 'Development Economics', code: 'ECO302'),
          CUCourse(name: 'International Economics', code: 'ECO401'),
        ],
      ),
      CUProgramme(
        name: 'BSc Social Work',
        courses: [
          CUCourse(name: 'Introduction to Social Work', code: 'SW101'),
          CUCourse(name: 'Human Behaviour & Social Environment', code: 'SW201'),
          CUCourse(name: 'Social Work Practice I', code: 'SW202'),
          CUCourse(name: 'Social Work Practice II', code: 'SW301'),
          CUCourse(name: 'Community Development', code: 'SW302'),
          CUCourse(name: 'Social Policy & Administration', code: 'SW401'),
        ],
      ),
      CUProgramme(
        name: 'BSc Psychology',
        courses: [
          CUCourse(name: 'Introduction to Psychology', code: 'PSY101'),
          CUCourse(name: 'Developmental Psychology', code: 'PSY201'),
          CUCourse(name: 'Social Psychology', code: 'PSY202'),
          CUCourse(name: 'Abnormal Psychology', code: 'PSY301'),
          CUCourse(name: 'Research Methods in Psychology', code: 'PSY302'),
          CUCourse(name: 'Counselling Psychology', code: 'PSY401'),
        ],
      ),
    ],
  ),

  // ─── School of Medical Sciences ───────────────────────────────────────
  CUFaculty(
    name: 'School of Medical Sciences',
    programmes: [
      CUProgramme(
        name: 'BSc Public Health',
        courses: [
          CUCourse(name: 'Introduction to Public Health', code: 'PH101'),
          CUCourse(name: 'Epidemiology', code: 'PH201'),
          CUCourse(name: 'Health Promotion & Education', code: 'PH202'),
          CUCourse(name: 'Environmental Health', code: 'PH301'),
          CUCourse(name: 'Biostatistics', code: 'PH302'),
          CUCourse(name: 'Global Health Policy', code: 'PH401'),
        ],
      ),
      CUProgramme(
        name: 'Physician Assistantship',
        courses: [
          CUCourse(name: 'Anatomy & Physiology', code: 'PA101'),
          CUCourse(name: 'Pathophysiology', code: 'PA201'),
          CUCourse(name: 'Clinical Medicine I', code: 'PA202'),
          CUCourse(name: 'Clinical Medicine II', code: 'PA301'),
          CUCourse(name: 'Pharmacology', code: 'PA302'),
          CUCourse(name: 'Medical Ethics', code: 'PA401'),
        ],
      ),
    ],
  ),

  // ─── School of Nursing & Midwifery ───────────────────────────────────
  CUFaculty(
    name: 'School of Nursing & Midwifery',
    programmes: [
      CUProgramme(
        name: 'BSc Nursing',
        courses: [
          CUCourse(name: 'Anatomy & Physiology', code: 'NUR101'),
          CUCourse(name: 'Fundamentals of Nursing', code: 'NUR201'),
          CUCourse(name: 'Medical-Surgical Nursing', code: 'NUR202'),
          CUCourse(name: 'Maternal & Child Health Nursing', code: 'NUR301'),
          CUCourse(name: 'Community Health Nursing', code: 'NUR302'),
          CUCourse(name: 'Mental Health Nursing', code: 'NUR401'),
          CUCourse(name: 'Nursing Research & Ethics', code: 'NUR402'),
        ],
      ),
    ],
  ),

  // ─── Central Law School ──────────────────────────────────────────────
  CUFaculty(
    name: 'Central Law School',
    programmes: [
      CUProgramme(
        name: 'LLB Law',
        courses: [
          CUCourse(name: 'Introduction to Law', code: 'LAW101'),
          CUCourse(name: 'Constitutional Law', code: 'LAW201'),
          CUCourse(name: 'Contract Law', code: 'LAW202'),
          CUCourse(name: 'Criminal Law', code: 'LAW301'),
          CUCourse(name: 'Tort Law', code: 'LAW302'),
          CUCourse(name: 'Commercial Law', code: 'LAW401'),
          CUCourse(name: 'Human Rights Law', code: 'LAW402'),
        ],
      ),
    ],
  ),
];

/// Flat list of all course names across all programmes (for lecturer dropdowns).
List<String> get allCourseNames {
  return cuFaculties
      .expand((f) => f.programmes)
      .expand((p) => p.courses)
      .map((c) => c.name)
      .toSet()
      .toList()
    ..sort();
}

/// Get programmes for a given faculty name.
List<CUProgramme> programmesForFaculty(String facultyName) {
  final faculty = cuFaculties.firstWhere(
    (f) => f.name == facultyName,
    orElse: () => cuFaculties.first,
  );
  return faculty.programmes;
}

/// Get courses for a given programme name.
List<CUCourse> coursesForProgramme(String programmeName) {
  for (final faculty in cuFaculties) {
    for (final programme in faculty.programmes) {
      if (programme.name == programmeName) {
        return programme.courses;
      }
    }
  }
  return [];
}
