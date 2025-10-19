-- Топ-5 самых рентабельных велосипедов(учитываются доход от аренды и расходы на ремонт)
-- Считает доход от аренды (rent_book.total_price), минус расходы на обслуживание (service_book.price) и считает прибыль и сортирует по ней.

SELECT 
    b.id AS bicycle_id,
    b.brand,
    b.model,
    COALESCE(SUM(r.total_price), 0) AS total_income,
    COALESCE(SUM(s.price), 0) AS total_service_cost,
    (COALESCE(SUM(r.total_price), 0) - COALESCE(SUM(s.price), 0)) AS profit
FROM bicycle b
LEFT JOIN rent_book r ON b.id = r.bicycle_id
LEFT JOIN service_book s ON b.id = s.bicycle_id
GROUP BY b.id, b.brand, b.model
ORDER BY profit DESC
LIMIT 5;


-- Доход по странам клиентов(сколько денег принесли клиенты из разных стран)
-- Группирует все аренды по странам клиентов,считает количество аренд, общую и среднюю сумму,и понимаем  из каких стран клиенты приносят наибольший доход.
SELECT 
    c.country,
    COUNT(r.id) AS rentals_count,
    SUM(r.total_price) AS total_revenue,
    ROUND(AVG(r.total_price), 2) AS avg_rent_price
FROM rent_book r
JOIN client c ON r.client_id = c.id
JOIN bicycle b ON r.bicycle_id = b.id
WHERE r.paid = TRUE
GROUP BY c.country
ORDER BY total_revenue DESC;

-- Средняя стоимость ремонта по сотрудникам(кто из механиков делает самые дорогие ремонты)
-- Показывает, сколько ремонтов сделал каждый сотрудник, и среднюю и общую стоимость работ

SELECT 
    s.name AS staff_name,
    s.position,
    COUNT(sb.id) AS service_count,
    ROUND(AVG(sb.price), 2) AS avg_service_price,
    SUM(sb.price) AS total_service_income
FROM service_book sb
JOIN staff s ON sb.staff_id = s.id
GROUP BY s.name, s.position
ORDER BY total_service_income DESC;

-- Статистика аренды по велосипедам( сколько раз каждый велосипед сдавался в аренду и средняя длительность)
-- Подсчитывает, сколько раз сдавался каждый велосипед,среднее время аренды, общую выручку
SELECT 
    b.brand,
    b.model,
    COUNT(r.id) AS rentals_count,
    ROUND(AVG(r.time), 2) AS avg_hours,
    SUM(r.total_price) AS total_income
FROM bicycle b
LEFT JOIN rent_book r ON b.id = r.bicycle_id
GROUP BY b.brand, b.model
ORDER BY rentals_count DESC;


-- Средние цены деталей по брендам (анализ стоимости комплектующих)
-- Анализирует ценовой диапазон деталей по брендам,показывает среднюю, минимальную и максимальную стоимость
SELECT 
    brand,
    COUNT(id) AS parts_count,
    ROUND(AVG(price), 2) AS avg_part_price,
    MAX(price) AS max_price,
    MIN(price) AS min_price
FROM detail
GROUP BY brand
ORDER BY avg_part_price DESC;
