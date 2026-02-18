/* =========================================================
   HR DATA ANALYSIS PROJECT USING SQL
   Author: Purushotham Sai
   Description: End-to-End HR & Hiring Analysis using SQL
   ========================================================= */


/* =========================================================
   SECTION 1: ORGANIZATION OVERVIEW
   ========================================================= */



/* 1.TO DISPLAY ALL THE EMPLOYEES IN THE ORGANISATION*/
SELECT count(*) FROM employees 

/*2.To display the number of employees per department with department name */
SELECT  department_name as Department,COUNT(employee_id) as Total_employees 
from employees join departments
on employees.department_id=departments.department_id 
group by department_name

/*3.To display the average salary of department  with department name*/
SELECT  department_name as Department,AVG(salary)as Department_Average_salary
from employees join departments
on employees.department_id=departments.department_id 
group by department_name

/*4.To display employees hired in last 3 years */
SELECT *
FROM employees
WHERE hire_date >= DATEADD(YEAR, -3, 
       (SELECT MAX(hire_date) FROM employees));

/*5.To find employees do not have a manager*/
select * from employees 
where manager_id is null;

/* =========================================================
   SECTION 2: SALARY ANALYSIS
   ========================================================= */


/*6.To find Highest Paid Employee in Each Department*/
select d.department_name, e.first_name, e.salary
from (
    select *,
           DENSE_RANK() over(
               partition by department_id
               order by salary desc 
           ) as rnk
    from employees 
) e
join departments d
on e.department_id = d.department_id
where rnk = 1;


/*7. To find Lowest Paid Employee in Each Department*/
select d.department_name, e.first_name, e.salary
from (
    select *,
           DENSE_RANK() over(
               partition by department_id
               order by salary asc 
           ) as rnk
    from employees 
) e
join departments d
on e.department_id = d.department_id
where rnk = 1;

/*8.To find employees earning more than the department avg salary */
select e.first_name as employee_name,
       d.department_name,
	   e.salary, 
	   e.department_avg_salary
	   from(
					select *,avg(salary) over (partition by department_id) as department_avg_salary from employees)
	   e inner join departments d 
	   on e.department_id=d.department_id
where salary>department_avg_salary



/*9.Top 3 Salaries in Each Department*/
select d.department_name, e.first_name, e.salary
from (
    select *,
           DENSE_RANK() over(
               partition by department_id
               order by salary asc 
           ) as rnk
    from employees 
) e
join departments d
on e.department_id = d.department_id
where rnk <=3;


/*10.To display employee getting more salary than his manager */
select e.first_name as Employee_name,
       e.salary as Employee_salary,
       m.first_name as Manager_name,
       m.salary as Manager_Salary 
       from employees e inner join employees m
       on e.manager_id=m.employee_id
where e.salary>m.salary


/* =========================================================
   SECTION 3: HIRING ANALYSIS
   ========================================================= */

/*11. To display no of employees hired in each year*/
select datepart(YEAR,hire_date), COUNT(employee_id)from employees
group by datepart(YEAR,hire_date)

/* 12.To display no of employees hired in each month*/
SELECT 
    MONTH(hire_date) AS month_number,
    DATENAME(MONTH, hire_date) AS month_name,
    COUNT(*) AS employee_count
FROM employees
GROUP BY MONTH(hire_date), DATENAME(MONTH, hire_date)
ORDER BY month_number;

/* 13. Latest Employee in Each Department*/
SELECT e.first_name,
       d.department_name,
       e.hire_date
FROM (
    SELECT *,
           ROW_NUMBER() OVER (
               PARTITION BY department_id
               ORDER BY hire_date DESC
           ) AS rn
    FROM employees
) e
JOIN departments d
ON e.department_id = d.department_id
WHERE rn = 1;

/*14. Employees Hired Within 30 Days of Previous Hire*/
SELECT first_name,
       hire_date,
       previous_hire_date
FROM (
    SELECT *,
           LAG(hire_date) OVER (ORDER BY hire_date) AS previous_hire_date
    FROM employees
) e
WHERE DATEDIFF(DAY, previous_hire_date, hire_date) <= 30;
/*14.To display employees working since 10 years*/
SELECT first_name,
       hire_date,
       DATEDIFF(YEAR, hire_date, GETDATE()) AS experience_years
FROM employees
WHERE DATEDIFF(YEAR, hire_date, GETDATE()) > 10;


/* =========================================================
   SECTION 4: ADVANCED ANALYTICS
   ========================================================= */


/*15.To find the running total of an employee salary */
select first_name as employee_name ,
hire_date,
salary,
running_total from(
			select *, sum (salary) over ( order by hire_date)as running_total  from employees )
employees 


/*16.To find the Salary Difference with  Previous Employee*/

select first_name as employee_name ,
salary,
Previous_salary,
salary-Previous_salary as salary_difference 
from(
			select *, lag(salary) over ( order by hire_date)as Previous_salary  from employees )
employees 
                                            

/* 17.To find Department Name  with Highest Average Salary*/ 
select department_id,AVG(salary)from employees
group by department_id
having avg(salary)=(select max(dept_avg)
					from(select avg(salary) as dept_avg 
					from employees 
					group by department_id
					)t
);
 /*18. To find Employeees with dupliacte  salaries  in the same department */
SELECT 
    e.first_name AS employee_name,
    d.department_name,
    e.salary
FROM employees e
JOIN departments d 
    ON e.department_id = d.department_id
WHERE EXISTS (
    SELECT 1
    FROM employees e2
    WHERE e2.department_id = e.department_id
      AND e2.salary = e.salary
      AND e2.employee_id <> e.employee_id
);

/* =========================================================
   SECTION 5: BUSINESS INSIGHTS
   ========================================================= */


/*19.Salary Band Classification */ 
select first_name,
       salary,
       case 
          when salary<5000 then 'LOW'
          when salary between 5000 and 10000 Then 'MEDIUM'
          else 'HIGH'
      end as salary_classification 
from employees;

/*20.To find departmentb wise strenth and average salary */
select d.department_name  ,count(employee_id) as Total_Employees ,
       avg(salary) as Dept_avg_salary from 
       employees e inner join departments d 
       on e.department_id=d.department_id
group by department_name

/*21.To find the Expereince_level of employees based on No of years that employeees has been working in the company*/
select first_name,
       hire_date,
       DATEDIFF(year,hire_date,'2002-01-04')as Eperience_Years,
       case 
         when DATEDIFF(year,hire_date,'2002-01-04')<=3 then 'Fresher '
         when DATEDIFF(year,hire_date,'2002-01-04') between 5 and 10 then 'Senior'
         else 'Expereinced'
end as Experience_level
from employees ;