create database techmartaDB
----------------------------customer table---------------------------------

Create table customers1( 
    CustID INT PRIMARY KEY, 
    CustName VARCHAR(100), 
    Email VARCHAR(200), 
    City VARCHAR(100) 
)
Insert into customers1 (CustID, CustName, Email, City) VALUES
(1, 'Amit Sharma', 'amit.sharma@gmail.com', 'Mumbai'),
(2, 'Ravi Kumar', 'ravi.kumar@yahoo.com', 'Delhi'),
(3, 'Priya Singh', 'priya.singh@gmail.com', 'Pune'),
(4, 'John Mathew', 'john.mathew@hotmail.com', 'Bangalore'),
(5, 'Sara Thomas', 'sara.thomas@gmail.com', 'Kochi'),
(6, 'Nidhi Jain', 'nidhi.jain@gmail.com', NULL);
 
select * from customers1;

-------------------------------product table-------------------------------------

Create table  Products1( 
    ProductID INT PRIMARY KEY, 
    ProductName VARCHAR(100), 
    Price DECIMAL(10,2), 
    Stock INT CHECK(Stock >= 0) 
) 
Insert into  Products1 (ProductID, ProductName, Price, Stock) VALUES
(101, 'Laptop Pro 14', 75000, 15),
(102, 'Laptop Air 13', 55000, 8),
(103, 'Wireless Mouse', 800, 50),
(104, 'Mechanical Keyboard', 3000, 20),
(105, 'USB-C Charger', 1200, 5),
(106, '27-inch Monitor', 18000, 10),
(107, 'Pen Drive 64GB', 600, 80);

select * from Products1;

--------------------------Order table--------------------------------------------

Create table Orders( 
    OrderID INT PRIMARY KEY, 
    CustID INT FOREIGN KEY REFERENCES customers1(CustID), 
    OrderDate DATE, 
    Status VARCHAR(20) 
)
Insert into  Orders (OrderID, CustID, OrderDate, Status) VALUES
(5001, 1, '2025-01-05', 'Pending'),
(5002, 2, '2025-01-10', 'Completed'),
(5003, 1, '2025-01-20', 'Completed'),
(5004, 3, '2025-02-01', 'Pending'),
(5005, 4, '2025-02-15', 'Completed'),
(5006, 5, '2025-02-18', 'Pending');

select * from Orders;

---------------------------Order details table---------------------------------------

Create table OrderDetails1( 
    DetailID INT PRIMARY KEY, 
    OrderID INT FOREIGN KEY REFERENCES Orders(OrderID), 
    ProductID INT FOREIGN KEY REFERENCES Products1(ProductID), 
    Qty INT CHECK(Qty > 0) 
)
Insert into  OrderDetails1(DetailID, OrderID, ProductID, Qty) values
(9001, 5001, 101, 1),
(9002, 5001, 103, 2),
(9003, 5002, 104, 1),
(9004, 5002, 103, 1),
(9005, 5003, 102, 1),
(9006, 5003, 105, 1),
(9007, 5003, 103, 3),
(9008, 5004, 106, 1),
(9009, 5005, 107, 4),
(9010, 5005, 104, 1),
(9011, 5006, 101, 1),
(9012, 5006, 107, 2);

select * from OrderDetails1; 

-----------------------------Payments---------------------------------------------------

Create table Payments( 
    PaymentID INT PRIMARY KEY, 
    OrderID INT FOREIGN KEY REFERENCES Orders(OrderID), 
    Amount DECIMAL(10,2), 
    PaymentDate DATE 
) 
Insert into Payments (PaymentID, OrderID, Amount, PaymentDate) values
(7001, 5002, 3300, '2025-01-11'),
(7002, 5003, 62000, '2025-01-22'),
(7003, 5005, 4500, '2025-02-16');
 
select * from Payments; 

---------------------------Queries----------------------------------------

--Q1. List customers who placed an order in the last 30 days. 
Select Distinct c.CustID, c.CustName, c.Email, c.City
From customers1 as c
Join Orders as o On o.CustID = c.CustID
Where  o.OrderDate >= '2025-01-01';
 
--Q2. Display top 3 products that generated the highest total sales amount. 
select top 3 p.ProductID, p.Productname,
sum(Qty * p.Price) as totalsales From Products1 P Join OrderDetails1 od On od.Productid = p.Productid
Group By p.ProductID, p.Productname Order By totalsales desc;
 
--Q3. For each city, show number of customers and total order count. 
Select c.City,Count(Distinct c.Custid) as Customercount,Count(o.orderid) as Ordercount
From customers1 C Left Join Orders o On o.Custid = c.Custid Group By c.City;
 
--Q4. Retrieve orders that contain more than 2 different products. 
Select Orderid From OrderDetails1
Group By Orderid Having Count(Distinct Productid) > 2;
 
--Q5. Show orders where total payable amount is greater than 10,000. 
Select Orderid,sum(Qty * p.Price) as totalamount
From OrderDetails1 o Join Products1 p On p.Productid = o.Productid
Group By Orderid Having sum(Qty * p.Price) > 10000;
 
--Q6. List customers who ordered the same product more than once. 
Select c.Custid,c.Custname,p.Productid,p.Productname
From customers1 c Join Orders o On o.Custid = c.Custid
Join OrderDetails1 od On od.Orderid = o.Orderid
Join Products1 p On p.Productid = od.Productid
Group By c.Custid, c.CustName, p.Productid, p.Productname Having Count(*) > 1;
 
--Q7. Display employee-wise order processing details 
Alter Table  Orders Add Employeeid INT;
Update Orders set Empid = 101 Where Orderid IN (5001, 5003, 5006);
Update Orders set Empid = 102 Where Orderid IN (5002, 5005);
UPdate Orders set Empid = 103 Where Orderid = 5004;

Select o.Empid,Count(o.Orderid) as totalorders,
sum(case when o.status = 'completed' then 1 else 0 end) as completedorders,
sum(case when o.status = 'pending' then 1 else 0 end) as pendingorders
From Orders o Group By o.Empid;
 
------------------------Views--------------------------------------------
--Q1. Create a view vw_LowStockProducts 
--Show only products with stock < 5. 
--View should be WITH SCHEMABINDING and Encrypted 
Create View v_LowStockProducts
with schemabinding,encryption as
Select p.Productid,p.Productname,p.Price,p.Stock
From dbo.Products1 as p Where p.Stock < 5;

Select * from v_LowStockProducts;

------------------------Functions----------------------------------

--Q1.Create a table-valued function: fn_GetCustomerOrderHistory(@CustID) 
--Return: OrderID, OrderDate, TotalAmount.
Create Function fn_GetCustomerOrderHistory (@CustID int)
Returns table as
Return
(
Select  o.Orderid,o.Orderdate,Sum (od.qty * p.price) as totalamount
From dbo.Orders o Join dbo.OrderDetails1 od 
On od.Orderid = o.orderid Join dbo.Products1 p 
On p.Productid = od.Productid Where o.Custid = @CustID
Group By o.Orderid, o.Orderdate
)
 
Select * from fn_GetCustomerOrderHistory(1);

------------------------------------------------------------------------------------ 

--Q2.Create a function fn_GetCustomerLevel(@CustID) 
--Logic: 
--Total purchase > 1,00,000 → "Platinum" 
--50,000–1,00,000 → "Gold" 
--Else → "Silver"
Create Function fn_getcustomerlevel (@custid int)
returns varchar(30) as
Begin
declare @total decimal(18,2);
select @total = sum(od.Qty * p.price) from Orders o
Join OrderDetails1 od On o.Orderid = od.Orderid
Join Products1 p On od.Productid = p.Productid where o.Custid = @Custid;

if @total > 100000 
   Return 'platinum';
if @total >= 50000 
   Return 'gold';
Return 'silver';
End

select dbo.fn_getcustomerlevel(1) as customerlevel;
  
-------------------------------Procedures------------------------------------

--Q1 Create a stored procedure to update product price 
--Rules: 
--Old price must be logged in a PriceHistory table 
--New price must be > 0 
--If invalid, throw custom error.
Create table PriceHistory
(
    Historyid INT IDENTITY(1,1) PRIMARY KEY,
    Productid INT NOT NULL,
    Oldprice DECIMAL(18,2) NOT NULL,
    updatedate DATETIME NOT NULL DEFAULT GETDATE()
)

create procedure sp_updateprice
    @Productid int,
    @newprice decimal(10,2) AS
Begin
    if @newprice <= 0
        raiserror('new price must be greater than zero', 16, 1);
    else if not exists (select 1 from Products1 where Productid = @Productid)
        raiserror('invalid product id', 16, 1);
    else
        update Products1 set price = @newprice where Productid = @Productid;
End
 
exec dbo.sp_updateprice @Productid = 101, @newprice = 80000;
 
------------------------------------------------------------------------------------

--Q2. Create a procedure sp_SearchOrders 
--Search orders by: 
--Customer Name 
--City 
--Product Name 
--Date range 
Create or Alter procedure sp_searchorders
    @Custname varchar(100) = null,
    @City varchar(100) = null,
    @Productname varchar(100) = null,
    @Startdate date = null,
    @Enddate date = null as
Begin
    select o.Orderid, c.CustName, c.City, o.Orderdate, p.Productname
    from Orders o Join customers1 c On o.Custid = c.Custid
    Join OrderDetails1 od On o.Orderid = od.Orderid Join Products1 p on od.Productid = p.Productid
    where (@CustName is null or c.CustName like '%' + @CustName + '%')
    and (@City is null or c.City = @City) and (@Productname is null or p.Productname like '%' + @Productname + '%')
    and (@Startdate is null or o.Orderdate >= @Startdate)and (@Enddate is null or o.Orderdate <= @Enddate);
End

----------------------------------------------Triggers--------------------------------------------------

--Q1.Create a trigger on Products 
--Prevent deletion of a product if it is part of any OrderDetails. 
Create Trigger trg_PreventProductDelete
On dbo.Products1     Instead of Delete As
Begin 
If Exists (Select 1 From  deleted d Join  dbo.OrderDetails1 od On d.Productid = od.Productid)
Begin 
  Raiserror('Cannot delete product. It is referenced in OrderDetails.', 16, 1);
  Rollback Transaction; 
  End
 Else

Begin
   Delete from  dbo.Products1   
   Where Productid in (select Productid from deleted);
End

End
 
delete from dbo.Products1 where productid = 999;

------------------------------------------------------------------------------------ 

--Q2. Create an AFTER UPDATE trigger on Payments 
--Log old and new payment values into a PaymentAudit table. 

Create table  PaymentAudit (
    Auditid INT IDENTITY(1,1) PRIMARY KEY,
    Paymentid INT NOT NULL,
    Oldamount DECIMAL(18,2),
    Newamount DECIMAL(18,2),
    Changedate DATETIME NOT NULL DEFAULT GETDATE()
)

Create Trigger trg_PaymentAudit On dbo.Payments
After Update As
Begin
    Insert into PaymentAudit(Paymentid, Oldamount, Newamount)
    select  d.Paymentid,d.Amount,i.Amount from deleted d
    Join  inserted i On d.paymentid = i.paymentid;
End
 
update dbo.payments
set amount = amount + 100, paymentdate = dateadd(day,1,paymentdate)
where paymentid = 3001;
 
select * from PaymentAudit;
 
---------------------------------------------------------------------------------

--Q3.Create an INSTEAD OF DELETE trigger on Customers 
--Logic: 
--If customer has orders → mark status as “Inactive” instead of deleting 
--If no orders → allow deletion
 
Create Trigger trg_CustomerDelete On dbo.customers1
Instead of Delete AS
Begin 
    Update c Set c.status = 'Inactive' from  dbo.customers1 c
    Join  deleted d On c.Custid = d.Custid
    Where Exists (select  1 from  dbo.Orders o where o.Custid = d.Custid)
 
    Delete  From  dbo.customers1 Where  
    Custid in (Select  d.Custid From deleted d Where NOT EXISTS(Select 1 From dbo.Orders o Where o.Custid = d.Custid))
end
 
insert into customers1(Custid, CustName, Email, City) values(1010,'sakthi','ksk@gmail.com','hyderabad');
 
delete from dbo.customers1 WHERE Custid = 1; 
delete from dbo.customers1 WHERE Custid = 1010; 
alter table dbo.customers1

add Cstatus varchar(20) default 'Active';

select Custid, CustName, Email, City, Cstatus from dbo.customers1;
 
 
 