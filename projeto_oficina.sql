-- 1. ESQUEMA
DROP DATABASE IF EXISTS oficina;
CREATE DATABASE oficina;
USE oficina;

CREATE TABLE Clients(
    idClient INT AUTO_INCREMENT PRIMARY KEY,
    Name VARCHAR(45) NOT NULL,
    CPF CHAR(11) UNIQUE
);

CREATE TABLE Vehicles(
    idVehicle INT AUTO_INCREMENT PRIMARY KEY,
    idVclient INT,
    Model VARCHAR(45),
    Plate CHAR(7) UNIQUE,
    FOREIGN KEY (idVclient) REFERENCES Clients(idClient)
);

CREATE TABLE Mechanics(
    idMechanic INT AUTO_INCREMENT PRIMARY KEY,
    Name VARCHAR(45),
    Address VARCHAR(45),
    Specialty VARCHAR(45)
);

CREATE TABLE ServiceOrders (
    idSO INT AUTO_INCREMENT PRIMARY KEY,
    idSOvehicle INT,
    IssueDescription VARCHAR(255),
    Status ENUM('Aberto', 'Em Conserto', 'Finalizado') DEFAULT 'Aberto',
    ServiceValue DECIMAL(10,2),
    PartValue DECIMAL(10,2),
    DateIssue DATE,
    FOREIGN KEY (idSOvehicle) REFERENCES Vehicles(idVehicle)
);

-- 2. DADOS PARA TESTE
INSERT INTO Clients (Name, CPF) VALUES ('Pollyne', '11122233344'), ('Jose Silva', '55566677788');
INSERT INTO Vehicles (idVclient, Model, Plate) VALUES (1, 'VW Gol', 'ABC1234'), (2, 'Fiat Uno', 'XYZ9876');
INSERT INTO Mechanics (Name, Specialty) VALUES ('Carlos', 'Motor'), ('Roberto', 'Suspensão');
INSERT INTO ServiceOrders (idSOvehicle, IssueDescription, Status, ServiceValue, PartValue, DateIssue) 
VALUES (1, 'Troca de óleo', 'Finalizado', 100.00, 50.00, '2026-04-20'),
       (2, 'Revisão Motor', 'Em Conserto', 500.00, 1200.00, '2026-04-24');
       
-- Query 1: Valor total da OS (Atributo Derivado) e Ordenação
SELECT idSO, (ServiceValue + PartValue) as Total_OS, Status 
FROM ServiceOrders 
ORDER BY Total_OS DESC;

-- Query 2: Filtro por Mecânico/Especialidade e Join
-- (Quais veículos estão com problema de motor?)
SELECT v.Model, v.Plate, so.IssueDescription 
FROM Vehicles v
JOIN ServiceOrders so ON v.idVehicle = so.idSOvehicle
WHERE so.IssueDescription LIKE '%Motor%';

-- Query 3: HAVING - Clientes que já gastaram mais de 1000 reais na oficina
SELECT c.Name, SUM(so.ServiceValue + so.PartValue) as GastoTotal
FROM Clients c
JOIN Vehicles v ON c.idClient = v.idVclient
JOIN ServiceOrders so ON v.idVehicle = so.idSOvehicle
GROUP BY c.idClient
HAVING GastoTotal > 1000;