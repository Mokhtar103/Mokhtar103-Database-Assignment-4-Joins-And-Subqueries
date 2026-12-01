# Task 20 — Developer A vs. Developer B

## 1. Same result?
Rows returned by A: 419,597
Rows returned by B: 419,597
How I proved they are identical: I Used Except in both directions,
Both queries return 0 row, which means Developer A and Developer B queries return the same result set

## 2. Actual execution plans
![Developer A plan](./screenshots/01-dev-a-actual-plan.png)
![Developer B plan](./screenshots/02-dev-b-actual-plan.png)

## 3. Operators

1. Index Scan (Nonclustered) — StudentProfiles :
- Logical operation: Index Scan
- Physical operation: Index Scan
- What it does: Reads entries from the nonclustered index on StudentProfiles
- Why SQL Server chose it: It needs to retrieve student IDs and student numbers, It
  estimated that scanning the index was cheaper than performing seek

2. Index Scan (Nonclustered) — Enrollments :
- Logical operation: Index Scan
- Physical operation: Index Scan
- What it does: Reads entries from the nonclustered index on Enrollments
- Why SQL Server chose it: It needs enrollment StudentIds to find matching students,
 Scanning the index may be cheaper than repeatedly searching it

3. Index Seek (Non Clustered) - Enrollments : 
- Logical operation: Index Seek
- Physical operation: Index Seek
- What it does: Reads entries from the nonclustered index on Enrollments
- Why SQL Server chose it: to search the index for enrollment records that match a particular StudentId, instead of scanning the entire index

4. Adaptive Join :
- Logical operation: Left Semi Join
- Physical operation: Adaptive Join
- What it does: Returns rows from the left input (StudentProfiles) that matches with rows from
  the right input (Enrollments)
- Why SQL Server chose it: Because an Adaptive Join can choose between Nested Loops and Hash Join at runtime based on the number of rows received, This gives SQL Server flexibility when the actual number of rows differs from estimates

5. Parallelism — Gather Streams :
- Logical operation: Gather Streams
- Physical operation: Parallelism (Gather Streams)
- What it does: Combines rows produced by multiple parallel threads into one output stream
- Why SQL Server chose it: The execution plan uses parallel processing, so the results from         different workers must be gathered together

6. Sort (in Delevoper B Plan Only) :
- Logical operation: Sort
- Physical operation: Sort
- What it does: Sorts the resulting rows by StudentNumber, then by Id, as requested by ORDER BY
- Why SQL Server chose it: to sort the rows as requested by ORDER BY before returning the result

7. SELECT :
- What it does: Represents the final output of the query
- Why SQL Server chose it: It is the root operator that returns the requested columns to the user

## 4. Duplicate enrollments (where each plan removes them)

1. Developer A : 

- DISTINCT removes duplicate combinations of Id and StudentNumber
  so each student appears only once
- SQL Server optimized the INNER JOIN + DISTINCT into a Left Semi Join inside the Adaptive Join

2. Developer B : 
- EXISTS checks whether at least one matching enrollment exists,
  so each student appears only once even if a student has 100 enrollments
- The Left Semi Join checks for a match and returns the student once

## 5. Seek / Scan / Sort / Aggregate (which ones, on which table)

1. Index Scan -> StudentProfiles and Enrollments tables (In Both Developers Plan)
2. Index Seek -> On Enrollments table (In Both Developers Plan)
3. Sort -> On StudentProfiles table (In Developer B Plan only)

## 6. STATISTICS IO and TIME
![Developer A statistics](./screenshots/03-dev-a-statistics-io-time.png)
![Developer B statistics](./screenshots/04-dev-b-statistics-io-time.png)
## 7. Five runs after warm-up
| Run | Order  | A elapsed (ms) | B elapsed (ms) |
|-----|--------|----------------|----------------|
| 1   | A → B  |     2391       |      2417      |
| 2   | B → A  |     2335       |      2279      |
| 3   | A → B  |     2369       |      2206      |
| 4   | B → A  |     2286       |      2281      |
| 5   | A → B  |     2316       |      2209      |
| Avg |        |     2339.4     |      2278.4    |
## 8. Comparison
| Metric                    | Developer A | Developer B |
|---------------------------|-------------|-------------|
| Returned rows             |    419597   |   419597    |
| Logical reads             |    20262    |   20262     |
| Physical reads            |      0      |     0       |
| Average CPU time (ms)     |    1456.4   |    1,906.8  |
| Average elapsed time (ms) |    2339.4   |    2278.4   |

Main logical operators -> Left semi join, Gather streams, Sort(Developer B only)
Main physical operators -> Index Scan, Index Seek, Adaptive Join, Parallelism, Sort(Developer B only)                
| Estimated subtree cost    |   15.4757   |    16.1273  |
Final conclusion -> Both queries produce identical results, but Developer A is slightly more efficient overall, it consumes less CPU time and has a lower estimated subtree cost, Developer B requires an additional Sort operator, which increases its estimated cost. Although Developer B has slightly lower elapsed time, the difference is small and may be affected by execution conditions, Therefore, Developer A is my preferred query based on the execution plans and measured CPU cost, Both queries are valid, and the performance difference is relatively small
## 9. Conclusion
Which one is faster, why, and could it flip if the data grows or the indexes change?

- Developer B was slightly faster in elapsed time (2,278.4 ms compared to 2,339.4 ms),
  while Developer A consumed less CPU time and had a lower estimated subtree cost

** Could the result flip?

- Yes, Data Grow means more students and enrollments can change the cost of scanning, joining, and sorting

- Indexes may change and that change might help avoid sorting

- Statistics change: SQL Server may choose a different execution plan based on updated statistics
