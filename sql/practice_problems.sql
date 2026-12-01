-- Exercices SQL de pratique (LeetCode, niveau Easy, MySQL)

-- Problème : Combine Two Tables (LeetCode n° 175, Easy)
-- Idée : LEFT JOIN depuis Person pour garder toutes les personnes, même sans adresse (city et state sont alors NULL).
SELECT firstName, lastName, city, state
FROM Person
LEFT JOIN Address
  ON Person.personId = Address.personId;

-- Problème : Customers Who Never Order (LeetCode n° 183, Easy)
-- Idée : LEFT JOIN Customers avec Orders, puis garder les clients dont customerId est NULL côté Orders.
SELECT name AS Customers
FROM Customers
LEFT JOIN Orders
  ON Customers.id = Orders.customerId
WHERE Orders.customerId IS NULL;

-- Problème : Big Countries (LeetCode n° 595, Easy)
-- Idée : un pays est grand si sa surface OU sa population atteint le seuil ; l'énoncé dit « au moins », donc >=.
SELECT name, population, area
FROM World
WHERE area >= 3000000 OR population >= 25000000;

-- Problème : Duplicate Emails (LeetCode n° 182, Easy)
-- Idée : regrouper par email et garder les groupes de plus d'une ligne (HAVING), sans filtrer sur une valeur précise.
SELECT email AS Email
FROM Person
GROUP BY email
HAVING COUNT(*) > 1;

-- Problème : Employees Earning More Than Their Managers (LeetCode n° 181, Easy)
-- Idée : auto-jointure ; e est l'employé, m est son manager (m.id = e.managerId), puis on compare les salaires.
SELECT e.name AS Employee
FROM Employee e
INNER JOIN Employee m
  ON e.managerId = m.id
 AND e.salary > m.salary;

-- Problème : Rising Temperature (LeetCode n° 197, Easy)
-- Idée : auto-jointure de Weather avec elle-même ; w1 est le jour, w2 la veille (DATEDIFF = 1), on garde si w1 est plus chaud.
SELECT w1.id
FROM Weather w1, Weather w2
WHERE DATEDIFF(w1.recordDate, w2.recordDate) = 1
  AND w1.temperature > w2.temperature;
