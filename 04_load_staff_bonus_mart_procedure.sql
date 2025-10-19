
-- Хранимая процедура загрузки витрины

CREATE OR REPLACE PROCEDURE load_staff_bonus_mart()
LANGUAGE plpgsql
AS $$
BEGIN
    TRUNCATE TABLE staff_bonus_mart;

    INSERT INTO staff_bonus_mart (year, month, staff_id, staff_name, bonus_amount)
    SELECT 
        EXTRACT(YEAR FROM d.date)::INT AS year,
        EXTRACT(MONTH FROM d.date)::INT AS month,
        s.id AS staff_id,
        s.name AS staff_name,

        ROUND(
            (
                (COALESCE(r.total_rent, 0) * 0.3) + 
                (COALESCE(sv.total_service, 0) * 0.8)
            ) *
            CASE 
                WHEN AGE(CURRENT_DATE, s.start_date) < INTERVAL '1 year' THEN 0.05
                WHEN AGE(CURRENT_DATE, s.start_date) < INTERVAL '2 year' THEN 0.10
                ELSE 0.15
            END
        , 2) AS bonus_amount
    FROM staff s

    LEFT JOIN (
        SELECT 
            staff_id, 
            DATE_TRUNC('month', date) AS d,
            SUM(total_price) AS total_rent
        FROM rent_book
        WHERE paid = TRUE
        GROUP BY staff_id, d
    ) r ON r.staff_id = s.id

    LEFT JOIN (
        SELECT 
            staff_id, 
            DATE_TRUNC('month', date) AS d,
            SUM(price) AS total_service
        FROM service_book
        GROUP BY staff_id, d
    ) sv ON sv.staff_id = s.id

    LEFT JOIN LATERAL (
        SELECT COALESCE(r.d, sv.d) AS date
    ) d ON TRUE;
END;
$$;

-- Вызов процедуры:
CALL load_staff_bonus_mart();
