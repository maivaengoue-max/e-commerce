CREATE DATABASE e_commerce;

use e_commerce;

CREATE TABLE clients (
    id int auto_increment KEY,
    nom VARCHAR(100)
);

CREATE TABLE produits (
    id int auto_increment KEY,
    nom VARCHAR(100),
    prix DECIMAL(10,2)
);

CREATE TABLE commandes (
    id int auto_increment KEY,
    client_id INT REFERENCES clients(id),
    date DATE,
    statut VARCHAR(50)
);

CREATE TABLE details_commandes (
    id int auto_increment KEY,
    commande_id INT REFERENCES commandes(id),
    produit_id INT REFERENCES produits(id),
    quantite INT
);

CREATE TABLE paiements (
    id int auto_increment KEY,
    commande_id INT REFERENCES commandes(id),
    montant DECIMAL(10,2)
);



INSERT INTO clients(nom) VALUES
('Jean'),
('Marie'),
('Paul'),
('Alice'),
('Kevin');

INSERT INTO produits(nom, prix) VALUES
('Laptop', 450),
('Souris', 25),
('Clavier', 40),
('Ecran', 200),
('Casque', 80);

INSERT INTO commandes(client_id, date, statut) VALUES
(1, '2025-01-10', 'livree'),
(2, '2025-01-15', 'annulee'),
(3, '2025-02-02', 'livree'),
(1, '2025-02-12', 'livree'),
(4, '2025-03-05', 'annulee'),
(5, '2025-03-18', 'livree'),
(2, '2025-04-01', 'livree');

INSERT INTO details_commandes(commande_id, produit_id, quantite) VALUES
(1,1,1),
(1,2,2),
(2,3,1),
(3,4,1),
(3,5,2),
(4,1,1),
(4,5,1),
(5,2,5),
(6,3,2),
(6,4,1),
(7,1,1);

INSERT INTO paiements(commande_id, montant) VALUES
(1,500),
(2,40),
(3,360),
(4,530),
(5,125),
(6,280),
(7,450);



delimiter $$
CREATE FUNCTION fn_ca_client(clientid INT)
RETURNS  DECIMAL(10,2) 
DETERMINISTIC
BEGIN
    DECLARE total DECIMAL(10,2);
    SELECT SUM(p.montant)
    INTO total
    FROM paiements p
    JOIN commandes c ON p.commande_id = c.id
    WHERE c.client_id = clientid;
    RETURN COALESCE(total,0);
END $$ 
delimiter $$;


CREATE VIEW vue1_clients_plus_500 AS
(SELECT c.id, c.nom, SUM(p.montant) AS total_depense
FROM clients c
JOIN commandes co ON c.id = co.client_id
JOIN paiements p ON co.id = p.commande_id
GROUP BY c.id, c.nom
HAVING SUM(p.montant) > 500);


CREATE VIEW vue2_produit_plus_commande AS
(SELECT pr.nom, SUM(dc.quantite) AS total_commandes
FROM produits pr
JOIN details_commandes dc ON pr.id = dc.produit_id
GROUP BY pr.nom
ORDER BY total_commandes DESC);



CREATE VIEW vue3_ca_par_mois AS
(SELECT
    EXTRACT(MONTH FROM c.date) AS mois,
    SUM(p.montant) AS chiffre_affaires
FROM commandes c
JOIN paiements p ON c.id = p.commande_id
GROUP BY mois
ORDER BY mois);



CREATE VIEW vue4_moyenne_commandes_client AS
(SELECT
    c.nom,
    AVG(p.montant) AS moyenne_commandes
FROM clients c
JOIN commandes co ON c.id = co.client_id
JOIN paiements p ON co.id = p.commande_id
GROUP BY c.nom);



CREATE VIEW vue5_total_par_produit AS
(SELECT
    pr.nom,
    SUM(dc.quantite * pr.prix) AS total
FROM produits pr
JOIN details_commandes dc ON pr.id = dc.produit_id
GROUP BY pr.nom);


CREATE VIEW vue6_client_plus_commandes AS
(SELECT
    c.nom,
    COUNT(co.id) AS nombre_commandes
FROM clients c
JOIN commandes co ON c.id = co.client_id
GROUP BY c.nom
ORDER BY nombre_commandes DESC);



CREATE VIEW vue7_ca_partition_mois AS
(SELECT
    EXTRACT(MONTH FROM c.date) AS mois,
    p.montant,
    SUM(p.montant) OVER(PARTITION BY EXTRACT(MONTH FROM c.date)) AS total_mois
FROM commandes c
JOIN paiements p ON c.id = p.commande_id);



CREATE VIEW vue8_commandes_par_produit AS
(SELECT
    pr.nom,
    COUNT(dc.commande_id) AS nb_commandes
FROM produits pr
JOIN details_commandes dc ON pr.id = dc.produit_id
GROUP BY pr.nom);



CREATE VIEW vue9_moyenne_paiement_client AS
(SELECT
    c.nom,
    AVG(p.montant) AS moyenne_paiement
FROM clients c
JOIN commandes co ON c.id = co.client_id
JOIN paiements p ON co.id = p.commande_id
GROUP BY c.nom);



CREATE VIEW vue10_produit_rentable AS
(SELECT
    pr.nom,
    SUM(dc.quantite * pr.prix) AS revenu
FROM produits pr
JOIN details_commandes dc ON pr.id = dc.produit_id
GROUP BY pr.nom
ORDER BY revenu DESC);


CREATE VIEW vue11_commandes_annulees AS
(SELECT
    COUNT(*) AS nb_annulees
FROM commandes
WHERE statut = 'annulee');



CREATE VIEW vue12_ca_trimestre AS
(SELECT
    EXTRACT(QUARTER FROM c.date) AS trimestre,
    SUM(p.montant) AS chiffre_affaires
FROM commandes c
JOIN paiements p ON c.id = p.commande_id
GROUP BY trimestre
ORDER BY trimestre);



CREATE VIEW vue13_distribution_commandes AS
(SELECT
    c.nom,
    COUNT(co.id) AS total_commandes
FROM clients c
LEFT JOIN commandes co ON c.id = co.client_id
GROUP BY c.nom);



CREATE VIEW vue14_croissance_ca_annee AS
(SELECT
    EXTRACT(YEAR FROM c.date) AS annee,
    SUM(p.montant) AS chiffre_affaires
FROM commandes c
JOIN paiements p ON c.id = p.commande_id
GROUP BY annee
ORDER BY annee);



CREATE VIEW vue15_client_plus_gros_paiement AS
(SELECT
    c.nom,
    MAX(p.montant) AS plus_gros_paiement
FROM clients c
JOIN commandes co ON c.id = co.client_id
JOIN paiements p ON co.id = p.commande_id
GROUP BY c.nom
ORDER BY plus_gros_paiement DESC);

