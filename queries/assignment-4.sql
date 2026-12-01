-- Task 01
SELECT
	c.Code AS CourseCode,
	c.Title AS CourseTitle,
	d.Name AS DepartmentName,
	c.CreditHours,
	c.Price AS CoursePrice
FROM [academic].[Courses] AS c
INNER JOIN [academic].[Departments] as d
ON c.DepartmentId = d.Id AND c.IsActive = 1
ORDER BY C.Price DESC, c.Code ASC

-- Task 02
SELECT
	d.Code AS DepartmentCode,
	d.Name AS DepartmentName,
	c.Code AS CourseCode,
	CASE
	WHEN c.Title IS NULL THEN 'No Courses Available'
	ELSE c.Title
	END AS CourseTitle
FROM [academic].[Departments] AS d
LEFT JOIN [academic].[Courses] AS c
ON d.Id = c.DepartmentId
ORDER BY DepartmentName ASC, CourseCode ASC

-- Task 03
SELECT
	sp.StudentNumber,
	CONCAT(u.FirstName, ' ',u.LastName) AS FullName,
	u.Email,
	CASE
	WHEN u.PhoneNumber IS NULL THEN 'Not Provided'
	ELSE u.PhoneNumber
	END AS Phone,
	sp.AdmissionDate,
	DATEDIFF(DAY, sp.AdmissionDate, GETDATE()) AS DaysSinceAdmission,
	sp.CurrentGpa
FROM [identity].[StudentProfiles] AS sp
INNER JOIN [identity].[Users] AS u
ON sp.UserId = u.Id
ORDER BY sp.AdmissionDate DESC, sp.StudentNumber ASC

-- Task 04
SELECT 
	c.Code AS CourseCode,
	c.Title AS CourseTitle,
	c.CreditHours,
	c.Price AS CoursePrice
FROM [academic].[Courses] AS c
LEFT JOIN [content].[CourseModules] AS cm
ON c.Id = cm.CourseId AND c.IsActive = 1
WHERE cm.Id IS NULL
ORDER BY c.CreditHours DESC, c.Title ASC

-- Task 05
SELECT
	sp.StudentNumber,
	i.InvoiceNumber,
	i.TotalAmount,
	i.PaidAmount,
	(i.TotalAmount - i.PaidAmount) AS RemainingAmount,
	i.DueAtUtc AS DueDate,
	DATEDIFF(DAY, GETDATE(),i.DueAtUtc) AS DaysUntilDue
FROM [identity].[StudentProfiles] AS sp
INNER JOIN [finance].[Invoices] AS i
ON sp.Id = i.StudentId
WHERE i.PaidAmount < i.TotalAmount
ORDER BY RemainingAmount DESC, I.InvoiceNumber ASC

-- Task 06
SELECT
    i.InvoiceNumber,
    i.TotalAmount AS InvoiceTotal,
    CASE
	WHEN p.Amount IS NULL THEN 0
	ELSE p.Amount
	END AS PaymentAmount,
    p.PaidAtUtc,
    CASE
	WHEN p.Status IS NULL THEN 'No Qualifying Payment'
	ELSE 'Payment Recorded'
	END AS PaymentStatus
FROM finance.Invoices i
LEFT JOIN finance.Payments p
    ON i.Id = p.InvoiceId
    AND p.Amount >= 500
ORDER BY i.InvoiceNumber ASC, PaidAtUtc DESC

-- Task 07
SELECT
	c.Title AS CourseTitle,
	CONCAT(c.Code, '-', s.SectionCode) AS Section,
	t.Name AS TermName,
	s.Capacity AS Seats,
	DATEDIFF(DAY, t.StartDate,t.EndDate) AS TermLengthInDays
FROM [academic].[Courses] AS c
INNER JOIN [delivery].[Sections] AS s
ON c.Id = s.CourseId
INNER JOIN [delivery].[AcademicTerms] AS t
ON s.TermId = t.Id
Where c.IsActive = 1
ORDER BY t.StartDate DESC, Section ASC

-- Task 08
SELECT
	sp.StudentNumber,
	CONCAT(u.FirstName, ' ', u.LastName) AS FullName,
	s.SectionCode AS Section,
	e.EnrolledAtUtc,
	e.FinalScore,
	CASE
	WHEN e.FinalGrade IS NULL THEN 'Pending'
	ELSE e.FinalGrade
	END AS Grade
FROM [identity].[StudentProfiles] AS sp
INNER JOIN [identity].[Users] AS u
ON sp.UserId = u.Id
INNER JOIN [delivery].[Enrollments] AS e
ON sp.Id = e.StudentId
INNER JOIN [delivery].[Sections] AS s
ON e.SectionId = s.Id
ORDER BY e.FinalScore DESC, sp.StudentNumber ASC

-- Task 09
SELECT 
	c.Title AS CourseTitle,
	cm.Title AS CourseModule,
	l.Title AS Lesson,
	l.EstimatedMinutes AS Minutes,
	CASE
	WHEN cm.Id IS NULL THEN 'Module Missing'
	WHEN l.Id IS NULL THEN 'Lesson Missing'
	WHEN l.IsPublished = 0 THEN 'Draft'
	ELSE 'Ready'
	END AS Status
FROM [academic].[Courses] AS c
LEFT JOIN [content].[CourseModules] AS cm
ON c.Id = cm.CourseId
LEFT JOIN [content].[Lessons] AS l
ON cm.Id = l.ModuleId
ORDER BY CourseTitle ASC, cm.SortOrder ASC, l.SortOrder ASC

-- Task 10
SELECT
	ip.EmployeeNumber,
	CONCAT(u.FirstName, ' ', u.LastName) AS FullName,
	ip.AcademicTitle AS Title,
	c.Title AS CourseTitle,
	s.SectionCode AS Section,
	DATEDIFF(MONTH, ip.HireDate, GETDATE()) AS MonthsOfService,
	CASE
	WHEN si.IsPrimary = 1 THEN 'Lead Instructor'
	ELSE 'Supporting Instructor'
	END AS Responsibility
FROM delivery.SectionInstructors AS si
INNER JOIN [identity].InstructorProfiles AS ip
ON si.InstructorId = ip.Id
INNER JOIN [identity].Users AS u
ON ip.UserId = u.Id
INNER JOIN delivery.Sections AS s
ON si.SectionId = s.Id
INNER JOIN academic.Courses AS c
ON s.CourseId = c.Id
ORDER BY ip.HireDate ASC, FullName ASC

-- TASK 11
SELECT 
	sp.StudentNumber,
	CONCAT(u.FirstName, ' ', u.LastName) AS Name,
	c.Code,
	c.Title AS CourseTitle,
	s.SectionCode AS Section,
	c.PassingScore AS PassMark,
	e.FinalScore AS Score,
	(e.FinalScore - c.PassingScore) AS Difference,
	CASE
	WHEN e.FinalScore < c.PassingScore THEN 'Failed'
	WHEN e.FinalScore IS NULL THEN 'Pending'
	ELSE 'Passed'
	END AS Result
FROM [identity].[StudentProfiles] AS sp
INNER JOIN [identity].[Users] AS u
ON sp.UserId = u.Id
INNER JOIN [delivery].[Enrollments] AS e
ON sp.Id = e.StudentId
INNER JOIN delivery.Sections AS s
ON e.SectionId = s.Id
INNER JOIN [academic].[Courses] AS c
ON s.CourseId = c.Id
ORDER BY CourseTitle ASC, Score DESC

-- Task 12
SELECT
	c.Title AS CourseTitle,
	s.SectionCode AS Section,
	s.Capacity,
	COUNT(e.Id) AS SeatsTaken,
	(s.Capacity - Count(e.Id)) As SeatsLeft,
	CAST(
        COUNT(e.Id) * 100.0 / NULLIF(s.Capacity, 0)
        AS DECIMAL(10,2)
    ) AS OccupancyPercent
FROM [academic].[Courses] AS c
INNER JOIN [delivery].[Sections] AS s
ON c.Id = s.CourseId
INNER JOIN [delivery].[Enrollments] AS e
ON s.Id = e.SectionId
INNER JOIN [ref].[EnrollmentStatuses] AS es
ON e.EnrollmentStatusId = es.Id
WHERE c.IsActive = 1 AND es.CountsTowardCapacity = 1
GROUP BY 
	c.Title,
    s.SectionCode,
    s.Capacity
HAVING COUNT(e.Id) >= 20
ORDER BY OccupancyPercent DESC, Section ASC;

-- Task 13
SELECT
	c.Code,
	c.Title AS CourseTitle,
	COUNT(e.FinalScore) AS Graded,
	MAX(e.FinalScore) AS Highest,
	MIN(e.FinalScore) AS Lowest,
	AVG(e.FinalScore) AS Average,
	SUM(
    CASE
        WHEN e.FinalScore >= c.PassingScore THEN 1
        ELSE 0
    END
) AS Passed,
	SUM(
    CASE
        WHEN e.FinalScore < c.PassingScore THEN 1
        ELSE 0
    END
) AS Failed
FROM [academic].[Courses] AS c
INNER JOIN [delivery].[Sections] AS s
ON c.Id = s.CourseId
INNER JOIN [delivery].[Enrollments] AS e
ON s.Id = e.SectionId
WHERE c.IsActive = 1 AND e.FinalScore IS NOT NULL
GROUP BY c.Code, c.Title
HAVING COUNT(e.FinalScore) >= 10 AND AVG(e.FinalScore) >= 85
ORDER BY Average DESC, c.Code ASC

-- Task 14
SELECT
	YEAR(e.EnrolledAtUtc) AS [Year],
	Month(e.EnrolledAtUtc) AS MonthNumber,
	DATENAME(MONTH, e.EnrolledAtUtc) AS MonthName,
	COUNT(*) AS Enrollments,
	COUNT(DISTINCT sp.Id) AS Students,
	COUNT(DISTINCT c.Id) AS Courses
FROM [delivery].[Enrollments] AS e
INNER JOIN [identity].[StudentProfiles] AS sp
ON e.StudentId = sp.Id
INNER JOIN [delivery].[Sections] AS s
ON e.SectionId = s.Id
INNER JOIN [academic].[Courses] AS c
ON s.CourseId = c.Id
WHERE
	e.EnrolledAtUtc >= '2026-01-01'
	AND e.EnrolledAtUtc <= '2026-12-31'
GROUP BY
	YEAR(e.EnrolledAtUtc),
	Month(e.EnrolledAtUtc),
	DATENAME(MONTH, e.EnrolledAtUtc)
HAVING COUNT(*) >= 20
ORDER BY [Year] ASC, MonthNumber ASC

-- Task 15
SELECT
	Code,
	Title,
	Price
FROM [academic].[Courses]
WHERE IsActive = 1
	AND Price > (
	SELECT AVG(Price)
	FROM [academic].[Courses]
	WHERE IsActive = 1
	)
ORDER BY Price DESC, Code ASC

-- Task 16
SELECT
	Code,
	Title,
	CreditHours,
	Price
FROM [academic].[Courses]
WHERE IsActive = 1
	AND CreditHours IN (
				SELECT TOP (2) CreditHours
			    FROM
			  (
				  SELECT DISTINCT CreditHours
				  FROM academic.Courses
				  WHERE IsActive = 1
			  ) AS CreditLevels
			  ORDER BY CreditHours DESC
)
ORDER BY CreditHours DESC, Price DESC, Code ASC

-- Task 17
SELECT Code,
	   Title,
	   CreditHours,
	   Price
FROM [academic].[Courses]
WHERE IsActive = 1
	AND Price = (
	SELECT MAX(Price)
	FROM [academic].[Courses]
	WHERE IsActive = 1 AND Price < (
	 SELECT MAX(Price)
            FROM academic.Courses
            WHERE IsActive = 1
	)
	)
ORDER BY CreditHours DESC, Title ASC, Code ASC

-- Task 18
SELECT
	d.Name AS DepartmentName,
	c.Code AS CourseCode,
	c.Title AS CourseTitle,
	c.Price
FROM [academic].[Courses] AS c
INNER JOIN [academic].[Departments] AS d
ON c.DepartmentId = d.Id
WHERE c.IsActive = 1
	AND Price = (
	 SELECT MAX(Price)
		  FROM academic.Courses AS c2
		  WHERE c2.IsActive = 1
			AND c2.DepartmentId = c.DepartmentId
)
ORDER BY d.Name, c.Title, c.Code

-- Task 19
SELECT
    d.Name AS DepartmentName,
    COUNT(*) AS GradedCourses,
    AVG(CourseAverages.CourseAverage) AS DepartmentAverage
FROM academic.Departments AS d
INNER JOIN
(
    SELECT
        c.DepartmentId,
        c.Id AS CourseId,
        AVG(e.FinalScore) AS CourseAverage
    FROM academic.Courses AS c
    INNER JOIN delivery.Sections AS s
        ON c.Id = s.CourseId
    INNER JOIN delivery.Enrollments AS e
        ON s.Id = e.SectionId
    WHERE e.FinalScore IS NOT NULL
    GROUP BY c.DepartmentId, c.Id
) AS CourseAverages
    ON d.Id = CourseAverages.DepartmentId
GROUP BY d.Id, d.Name
ORDER BY DepartmentAverage DESC, DepartmentName ASC

-- Task 20

-- Developer A
SELECT DISTINCT
    s.Id,
    s.StudentNumber
FROM [identity].StudentProfiles AS s
INNER JOIN delivery.Enrollments AS e
ON e.StudentId = s.Id
ORDER BY s.StudentNumber, s.Id;

-- Developer B
SELECT
    s.Id,
    s.StudentNumber
FROM [identity].StudentProfiles AS s
WHERE EXISTS
(
SELECT 1
FROM delivery.Enrollments AS e
WHERE e.StudentId = s.Id
)
ORDER BY s.StudentNumber, s.Id;

-- 20.1

-- Rows returned by Developer A but not B
SELECT DISTINCT s.Id, s.StudentNumber
FROM [identity].StudentProfiles AS s
INNER JOIN delivery.Enrollments AS e
    ON e.StudentId = s.Id
EXCEPT
SELECT s.Id, s.StudentNumber
FROM [identity].StudentProfiles AS s
WHERE EXISTS
(
    SELECT 1
    FROM delivery.Enrollments AS e
    WHERE e.StudentId = s.Id
);

-- Rows returned by Developer B but not A
SELECT s.Id, s.StudentNumber
FROM [identity].StudentProfiles AS s
WHERE EXISTS
(
    SELECT 1
    FROM delivery.Enrollments AS e
    WHERE e.StudentId = s.Id
)
EXCEPT
SELECT DISTINCT s.Id, s.StudentNumber
FROM [identity].StudentProfiles AS s
INNER JOIN delivery.Enrollments AS e
    ON e.StudentId = s.Id

-- 20.2
-- Developer A
SET STATISTICS IO ON
SET STATISTICS TIME ON
SELECT DISTINCT s.Id, s.StudentNumber
FROM [identity].StudentProfiles AS s
INNER JOIN delivery.Enrollments AS e
    ON e.StudentId = s.Id

SET STATISTICS TIME OFF
SET STATISTICS IO OFF

-- Developer B
SET STATISTICS IO ON
SET STATISTICS TIME ON
SELECT
    s.Id,
    s.StudentNumber
FROM [identity].StudentProfiles AS s
WHERE EXISTS
(
SELECT 1
FROM delivery.Enrollments AS e
WHERE e.StudentId = s.Id
)
ORDER BY s.StudentNumber, s.Id;

SET STATISTICS TIME OFF
SET STATISTICS IO OFF
