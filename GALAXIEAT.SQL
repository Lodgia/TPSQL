CREATE TABLE Restaurants (
    IdRestaurant INTEGER PRIMARY KEY AUTOINCREMENT,
    Name         VARCHAR(100) NOT NULL,
    Planet       VARCHAR(100) NOT NULL,
    Opening_year INTEGER      NOT NULL
);


CREATE TABLE Employees (
    IdEmployees   INTEGER PRIMARY KEY AUTOINCREMENT,
    Firstname     VARCHAR(100) NOT NULL,
    Lastname      VARCHAR(100) NOT NULL,
    Role          VARCHAR(100) NOT NULL,
    IdRestaurant  INTEGER      NOT NULL,
    FOREIGN KEY (IdRestaurant) REFERENCES Restaurants(IdRestaurant)
);


CREATE TABLE Dishes (
    IdDishes  INTEGER PRIMARY KEY AUTOINCREMENT,
    Name      VARCHAR(100) NOT NULL,
    Price     REAL         NOT NULL,
    Category  VARCHAR(100) NOT NULL
);


CREATE TABLE Orders (
    IdOrders      INTEGER PRIMARY KEY AUTOINCREMENT,
    IdRestaurant  INTEGER      NOT NULL,
    Total_amount  REAL         NOT NULL,
    Customer_name VARCHAR(100) NOT NULL,
    FOREIGN KEY (IdRestaurant) REFERENCES Restaurants(IdRestaurant)
);


CREATE TABLE OrderItems (
    IdOrderItems INTEGER PRIMARY KEY AUTOINCREMENT,
    IdOrders     INTEGER NOT NULL,
    IdDishes     INTEGER NOT NULL,
    Quantity     INTEGER NOT NULL,
    FOREIGN KEY (IdOrders) REFERENCES Orders(IdOrders),
    FOREIGN KEY (IdDishes) REFERENCES Dishes(IdDishes)
);




-- =========================================
-- 2. MODIFICATIONS DES TABLES (ALTER)
-- =========================================


ALTER TABLE Employees
ADD COLUMN hire_date DATE;


ALTER TABLE Dishes
ADD COLUMN is_vegan BOOLEAN;


ALTER TABLE Orders
RENAME TO CustomerOrders;


-- =========================================
-- 3. INSERTION DE DONNEES (DML)
-- =========================================


INSERT INTO Restaurants (Name, Planet, Opening_year)
VALUES ('Milky Way Diner', 'Terre', 2480),
       ('Galaxieat', 'Saturne', 2467),
       ('Stellar Snacks', 'Vénus', 2481),
       ('Orbit Eats', 'Mercure', 2480),
       ('Solar Spoons', 'Soleil', 2481);


INSERT INTO Dishes (Name, Price, Category, is_vegan)
VALUES ('Burger d''Astéroïde', 12.5, 'Burgers', 0)
       ('Salade de Comète', 10.0, 'Salades', 1),
       ('Salade de Césaius', 11.0, 'Salades', 0),
       ('Pizza de Planète', 15.0, 'Pizzas', 0),
       ('Tacos de Trou Noir', 8.0, 'Tacos', 0),
       ('Pâtes de Supernova', 14.0, 'Pâtes', 1),
       ('Wrap de Galaxie', 9.5, 'Wraps', 1),
       ('Sushi de Satellite', 18.0, 'Sushis', 0)
       ('Coca-Zoba', 3.0, 'Boissons', 0),
       ('Limonade de Lune', 2.5, 'Boissons', 1)
       ('Eau de Comète', 1.0, 'Boissons', 1);


INSERT INTO Employees (Firstname, Lastname, Role, IdRestaurant, hire_date)
VALUES ('Zorglub', 'X8', 'Chef cuisinier', 1, '2485-01-01'),
       ('Luna', 'Y9', 'Cheffe de salle', 2, '2486-02-15'),
       ('Orion', 'Z7', 'Serveur', 4, '2487-03-20'),
       ('Nova', 'W6', 'Chef cuisinier', 2, '2488-04-25'),
       ('Pafito', 'WD40', 'Serveur', 3, '2489-05-30'),
       ('Zobito', '67X', 'Cuisinier', 3, '2487-06-10'),
       ('Armelos', '69D', 'Patron/Chef cuisinier', 2, '2480-07-15'),
       ('TimoteimusPrime', '22X', 'Patron/Chef de salle', 2, '2422-01-22')
       ('Astro', '1Z', 'Serveur', 1, '2487-08-05'),
    ('Cosmo', '2Y', 'Serveur', 1, '2487-08-06'),
    ('Galaxia', '3Z', 'Cuisinière', 4, '2487-08-07'),
    ('Nebula', '4W', 'Serveuse', 5, '2487-08-08'),
    ('Stellar', '5D', 'Chef cuisinier', 5, '2487-08-09');


-- =========================================
-- 4. PREMIERES REQUETES (SELECT de base)
-- =========================================
SELECT * FROM Restaurants;


SELECT IdDishes, Name, Price, Category, is_vegan
FROM Dishes
ORDER BY Price DESC;


SELECT IdEmployees, Firstname, Lastname, Role, IdRestaurant, hire_date
FROM Employees
ORDER BY Role ASC;


SELECT IdDishes, Name, Price, Category
FROM Dishes
WHERE is_vegan = 1;


SELECT *
FROM Dishes
WHERE Price > (
    SELECT AVG(Price)
    FROM Dishes
);


-- ====================
-- 4. Gestion des null
-- ====================


SELECT * FROM Dishes WHERE is_vegan IS NULL;


SELECT *
FROM Dishes
WHERE is_vegan IS NULL;


-- =====================================
-- 5. Création et gestion des commandes
-- =====================================


-- Calculer pour chaque commande : Nombre total d’articles + montant total
SELECT o.IdOrders,
       SUM(oi.Quantity) AS total_articles,
       o.Total_amount,
       CAST(SUM(oi.Quantity) AS REAL) / o.Total_amount AS articles_par_unite_montant
FROM CustomerOrders AS o
JOIN OrderItems AS oi
    ON o.IdOrders = oi.IdOrders
GROUP BY o.IdOrders, o.Total_amount;


-- Lister les commandes triées par montant décroissant
SELECT IdOrders, IdRestaurant, Total_amount, Customer_name
FROM CustomerOrders
ORDER BY Total_amount DESC;
-- ===================================================
-- 6. Jointures
-- ===================================================




-- Liste des employés avec le nom de leur restaurant.


SELECT CONCAT(e.Firstname, ' ', e.Lastname) AS full_name,
       r.Name AS restaurant_name
FROM Employees AS e
JOIN Restaurants AS r
    ON e.IdRestaurant = r.IdRestaurant;




--Liste des plats commandés avec : (name (Dishes) / (name of customers) /planète (Restaurant))


SELECT d.Name                              AS dish_name,
       co.Customer_name                    AS customer_name,
       r.Planet                            AS restaurant_planet
FROM OrderItems AS oi
JOIN Dishes AS d
    ON oi.IdDishes = d.IdDishes
JOIN Orders AS co
    ON oi.IdOrders = co.IdOrders
JOIN Restaurants AS r
    ON co.IdRestaurant = r.IdRestaurant;


 -- Lister tous les restaurants avec leur nombre d’employés.


 SELECT r.IdRestaurant,
       r.Name          AS restaurant_name,
       r.Planet,
       COUNT(e.IdEmployees) AS nb_employes
FROM Restaurants AS r
LEFT JOIN Employees AS e
    ON r.IdRestaurant = e.IdRestaurant
GROUP BY r.IdRestaurant, r.Name, r.Planet
ORDER BY nb_employes DESC;


-- ==========================
-- 7 Mise à jour intelligente
-- ==========================




UPDATE Dishes
SET Price = CASE
                WHEN Price > 12 THEN Price * 0.9   --Si le plat coûte > 12 → réduction de 10%
                ELSE Price * 0.95   ---Sinon → réduction de 5%
            END
;
-- ================
-- 8. Suppressions
-- ================


-- Supprimer tous les plats à prix NULL (si existant)


DELETE FROM Dishes
WHERE Price IS NULL;


-- Supprimer les commandes de test dont le total est inférieur à 5.


DELETE FROM CustomerOrders
WHERE Total_amount < 5;
-- =============================
-- 9 Mini-analyse finale
-- ============================


--Prix moyen des plats par catégorie.
SELECT Category,
       AVG(Price) AS avg_price
FROM Dishes
GROUP BY Category
ORDER BY avg_price DESC;


-- Montant total des ventes.


SELECT SUM(Total_amount) AS total_ventes
FROM CustomerOrders;


-- Les 3 plats les plus chers.


SELECT IdDishes, Name, Price, Category
FROM Dishes
ORDER BY Price DESC
LIMIT 3;


-- Les employés dont le nom contient la lettre “a”


SELECT IdEmployees, Firstname, Lastname, Role, IdRestaurant, hire_date
FROM Employees
WHERE Firstname LIKE '%a%'
   OR Lastname  LIKE '%a%';