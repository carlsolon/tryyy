/*
SQLyog Community v13.3.0 (64 bit)
MySQL - 10.4.32-MariaDB : Database - coffee
*********************************************************************
*/

/*!40101 SET NAMES utf8 */;

/*!40101 SET SQL_MODE=''*/;

/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;
CREATE DATABASE /*!32312 IF NOT EXISTS*/`coffee` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci */;

USE `coffee`;

/*Table structure for table `inventory` */

DROP TABLE IF EXISTS `inventory`;

CREATE TABLE `inventory` (
  `Id` int(11) NOT NULL AUTO_INCREMENT,
  `Category` varchar(50) NOT NULL,
  `ProductName` varchar(50) NOT NULL,
  `Quantity` int(50) NOT NULL,
  `Price` int(50) NOT NULL,
  PRIMARY KEY (`Id`)
) ENGINE=InnoDB AUTO_INCREMENT=16 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

/*Data for the table `inventory` */

insert  into `inventory`(`Id`,`Category`,`ProductName`,`Quantity`,`Price`) values 
(5,'Coffee','Hong Salted Caramel',50,135),
(6,'Milk Tea','Pearl Milktea',26,60),
(7,'Milk Tea','Caramel Milktea',50,60),
(8,'Dessert','Waffle',76,50),
(9,'Fruit Tea','Kiwi',100,45),
(10,'Fruit Tea','Yogurt Lychee',50,45),
(11,'Fruit Tea','Grapefruit',50,45),
(12,'Fruit Tea','Mango Lait',50,100),
(14,'Milk Tea','hokkaido',20,120);

/*Table structure for table `loginattempts` */

DROP TABLE IF EXISTS `loginattempts`;

CREATE TABLE `loginattempts` (
  `Id` int(11) NOT NULL AUTO_INCREMENT,
  `Username` varchar(255) NOT NULL,
  `AttemptTime` timestamp NOT NULL DEFAULT current_timestamp(),
  `Status` enum('Success','Failed') NOT NULL,
  `Timestamp` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`Id`)
) ENGINE=InnoDB AUTO_INCREMENT=19 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

/*Data for the table `loginattempts` */

insert  into `loginattempts`(`Id`,`Username`,`AttemptTime`,`Status`,`Timestamp`) values 
(1,'cejay','2025-03-20 12:03:15','Success','2025-03-20 12:03:15'),
(2,'cejay','2025-03-20 12:03:46','Failed','2025-03-20 12:03:46'),
(3,'cejay','2025-03-20 12:03:47','Failed','2025-03-20 12:03:47'),
(4,'cejay','2025-03-20 12:03:48','Failed','2025-03-20 12:03:48'),
(5,'cejay','2025-03-20 12:03:49','Failed','2025-03-20 12:03:49'),
(6,'cejay','2025-03-20 12:03:51','Failed','2025-03-20 12:03:51'),
(7,'degs','2025-03-20 12:09:01','Failed','2025-03-20 12:09:01'),
(8,'cejay','2025-03-20 12:13:46','Failed','2025-03-20 12:13:46'),
(9,'cejay','2025-03-20 12:13:49','Failed','2025-03-20 12:13:49'),
(10,'Yuri','2025-03-20 12:19:09','Success','2025-03-20 12:19:09'),
(11,'cejay','2025-03-20 20:46:48','Failed','2025-03-20 20:46:48'),
(12,'degs','2025-03-20 20:47:10','Failed','2025-03-20 20:47:10'),
(13,'cejay','2025-03-20 21:06:23','Failed','2025-03-20 21:06:23'),
(14,'cejay','2025-03-20 21:06:30','Success','2025-03-20 21:06:30'),
(15,'degs','2025-03-20 21:12:14','Failed','2025-03-20 21:12:14'),
(16,'degs','2025-03-20 21:12:24','Failed','2025-03-20 21:12:24'),
(17,'cejay','2025-03-20 21:12:36','Success','2025-03-20 21:12:36'),
(18,'cejay','2025-03-20 21:18:06','Success','2025-03-20 21:18:06');

/*Table structure for table `orders` */

DROP TABLE IF EXISTS `orders`;

CREATE TABLE `orders` (
  `Id` int(11) NOT NULL AUTO_INCREMENT,
  `Category` varchar(50) NOT NULL,
  `ProductName` varchar(50) NOT NULL,
  `Quantity` int(50) NOT NULL,
  `Price` int(50) NOT NULL,
  `TotalPrice` int(50) NOT NULL,
  `DateAndTime` datetime NOT NULL,
  PRIMARY KEY (`Id`)
) ENGINE=InnoDB AUTO_INCREMENT=12 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

/*Data for the table `orders` */

insert  into `orders`(`Id`,`Category`,`ProductName`,`Quantity`,`Price`,`TotalPrice`,`DateAndTime`) values 
(1,'Coffee','Americano',5,70,350,'2024-12-17 15:13:12'),
(2,'Coffee','Hong Latte',2,110,220,'2024-12-17 15:13:29'),
(3,'Fruit Tea','Kiwi',2,45,90,'2024-12-17 15:13:47'),
(4,'Coffee','Hong Seasalt',23,110,2530,'2024-12-17 15:14:41'),
(5,'Coffee','Hong Salted Caramel',5,135,675,'2024-12-17 15:17:47'),
(6,'Dessert','Waffle',5,50,250,'2024-12-17 15:18:18'),
(7,'Coffee','Hong Kong Latte',50,90,4500,'2024-12-17 15:39:56'),
(8,'Coffee','Hong Latte',30,100,3000,'2025-03-11 13:19:59'),
(9,'Milk Tea','Pearl Milktea',12,60,720,'2025-03-19 09:37:07'),
(10,'Dessert','Waffle',12,50,600,'2025-03-19 09:37:07'),
(11,'Coffee','Americano',20,80,1600,'2025-03-19 09:38:32');

/*Table structure for table `products` */

DROP TABLE IF EXISTS `products`;

CREATE TABLE `products` (
  `Id` int(11) NOT NULL AUTO_INCREMENT,
  `Category` varchar(50) DEFAULT NULL,
  `ProductName` varchar(50) DEFAULT NULL,
  `Quantity` int(11) DEFAULT NULL,
  `Price` int(11) DEFAULT NULL,
  PRIMARY KEY (`Id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

/*Data for the table `products` */

/*Table structure for table `users` */

DROP TABLE IF EXISTS `users`;

CREATE TABLE `users` (
  `Id` int(11) NOT NULL AUTO_INCREMENT,
  `Name` varchar(50) NOT NULL,
  `ContactNo` varchar(11) NOT NULL,
  `Address` varchar(100) NOT NULL,
  `Username` varchar(50) NOT NULL,
  `Password` varchar(50) NOT NULL,
  `Role` varchar(50) NOT NULL,
  `Gender` varchar(10) DEFAULT NULL,
  `FailedAttempts` int(11) DEFAULT 0,
  PRIMARY KEY (`Id`)
) ENGINE=InnoDB AUTO_INCREMENT=15 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

/*Data for the table `users` */

insert  into `users`(`Id`,`Name`,`ContactNo`,`Address`,`Username`,`Password`,`Role`,`Gender`,`FailedAttempts`) values 
(11,'Rj','09346234567','Mankilan','sinsano','Repxqxo_12','Admin','Female',0),
(12,'carl','0950674553','talisay','cejay','Zonyz_@04','Cashier','male',0),
(13,'Deguilmo','09345623451','San Miguel','degs','Qoarmx-16','Admin','Male',0),
(14,'Domingo','09673489067','Maragusan','charl','Kenkzpvvgmt@vsy1','Cashier','Male',0);

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;
