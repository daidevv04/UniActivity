Feature: Khởi tạo fixture dùng chung

  Scenario: Tạo dữ liệu nền và token
    * def adminLogin = call read('this:login.feature') { username: '#(admin.username)', password: '#(admin.password)' }
    * def adminToken = adminLogin.accessToken
    * def adminAuth = 'Bearer ' + adminToken
    Given url baseUrl
    * configure headers = { Authorization: '#(adminAuth)' }

    And path '/admin/academic-years/api'
    And request { code: '#("NH2026-" + test.id)', startYear: 2026, endYear: 2027, status: 'ACTIVE' }
    When method post
    Then status 200
    * def academicYearId = response.id

    And path '/admin/faculties/api'
    And request { code: '#("CNTT-" + test.id)', name: 'Khoa Công nghệ thông tin', status: 'ACTIVE' }
    When method post
    Then status 200
    * def facultyId = response.id

    And path '/admin/semesters/api'
    And request { name: 'Học kỳ 1 năm học 2026-2027', startDate: '2026-08-01', endDate: '2026-12-31', isCurrent: true }
    When method post
    Then status 200
    * def semesterId = response.id

    * def classA = call read('this:create-class.feature') { adminToken: '#(adminToken)', code: '#("CNTT01-" + test.id)', name: 'Công nghệ thông tin 01', facultyId: '#(facultyId)', academicYearId: '#(academicYearId)' }
    * def classB = call read('this:create-class.feature') { adminToken: '#(adminToken)', code: '#("CNTT02-" + test.id)', name: 'Công nghệ thông tin 02', facultyId: '#(facultyId)', academicYearId: '#(academicYearId)' }

    * def managerA = call read('this:create-user.feature') { adminToken: '#(adminToken)', email: 'tuan.le@example.test', fullName: 'Lê Minh Tuấn', role: 'MANAGER', classId: '#(classA.id)' }
    * def managerALogin = call read('this:login.feature') { username: '#(managerA.username)', password: '#(test.password)' }

    * def studentA = call read('this:create-user.feature') { adminToken: '#(adminToken)', email: 'an.nguyen@example.test', fullName: 'Nguyễn Văn An', classId: '#(classA.id)' }
    * def studentB = call read('this:create-user.feature') { adminToken: '#(adminToken)', email: 'binh.tran@example.test', fullName: 'Trần Thị Bình', classId: '#(classA.id)' }
    * def studentALogin = call read('this:login.feature') { username: '#(studentA.username)', password: '#(test.password)' }

    * def now = java.time.LocalDateTime.now()
    * def openActivity = call read('this:create-activity.feature') { adminToken: '#(adminToken)', name: 'Ngày hội tư vấn hướng nghiệp', start: '#(now.plusDays(5).withNano(0).toString())', end: '#(now.plusDays(5).plusHours(2).withNano(0).toString())', deadline: '#(now.plusDays(4).withNano(0).toString())', status: 'OPEN', semesterId: '#(semesterId)' }
    * call read('this:create-slot.feature') { adminToken: '#(adminToken)', activityId: '#(openActivity.id)', classId: '#(classA.id)', maxQuantity: 100 }

    * def liveActivity = call read('this:create-activity.feature') { adminToken: '#(adminToken)', name: 'Chương trình hiến máu tình nguyện', start: '#(now.minusHours(1).withNano(0).toString())', end: '#(now.plusHours(2).withNano(0).toString())', deadline: '#(now.plusHours(1).withNano(0).toString())', status: 'OPEN', semesterId: '#(semesterId)', latitude: 10.762622, longitude: 106.660172, checkinRadius: 100 }
    * call read('this:create-slot.feature') { adminToken: '#(adminToken)', activityId: '#(liveActivity.id)', classId: '#(classA.id)', maxQuantity: 100 }

    Given url baseUrl
    * configure headers = { Authorization: '#(adminAuth)' }
    And path '/admin/activities/api', liveActivity.id, 'score-options'
    And request { name: 'Tham gia', scoreCategory: '3.1', scoreValue: 5 }
    When method post
    Then status 200
    * def scoreOptionId = response.id

    * def fixture =
      """
      {
        adminToken: '#(adminToken)',
        academicYearId: '#(academicYearId)',
        facultyId: '#(facultyId)',
        classAId: '#(classA.id)',
        classBId: '#(classB.id)',
        joinCode: '#(classA.joinCode)',
        semesterId: '#(semesterId)',
        studentA: '#(studentA)',
        studentB: '#(studentB)',
        studentAToken: '#(studentALogin.accessToken)',
        studentARefreshToken: '#(studentALogin.refreshToken)',
        managerAToken: '#(managerALogin.accessToken)',
        openActivityId: '#(openActivity.id)',
        liveActivityId: '#(liveActivity.id)',
        scoreOptionId: '#(scoreOptionId)'
      }
      """
