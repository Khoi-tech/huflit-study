-- Xóa vĩnh viễn bảng course_metadata
DROP TABLE course_metadata PURGE;
-- Tạo bảng lưu dữ liệu truyền thống và dữ liệu JSON
CREATE TABLE course_metadata (
  meta_id     NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  course_id   NUMBER REFERENCES courses(course_id),
  meta_data   JSON NOT NULL -- Thông tin lưu trữ bằng JSON
);
--==============================================================================
DECLARE
    v_json JSON;
BEGIN
    v_json := JSON('{    "language": "English",
                        "max_students":45,
                        "online":false,
                        "tags":["database","sql","oracle"],
                        "materials":{
                            "textbook":"Oracle 23ai: The Definitive Guide",
                            "online_resources": ["docs.oracle.com","livesql.oracle.com"]
                        }
    }');
    INSERT INTO course_metadata(course_id,meta_data)
    VALUES (1,v_json);
END;
-- ===========================================================================
select * from course_metadata;
-- ===========================================================================
-- Cập nhật dữ liệu sử dụng JSON_TRANSFORM
UPDATE course_metadata
SET meta_data = JSON_TRANSFORM(meta_data, SET '$.language'='Vietnamese')
WHERE course_id=1;
--============================================================================
UPDATE course_metadata
SET meta_data = JSON_TRANSFORM(meta_data, 
                    SET '$.max_students' = 80,
                    SET '$.online' = true)
WHERE course_id = 1;
--============================================================================
UPDATE course_metadata
SET meta_data = JSON_TRANSFORM(meta_data, SET '$.rating'=4.5)
WHERE course_id=1;
-- ===========================================================================
UPDATE course_metadata
SET meta_data = JSON_TRANSFORM(meta_data, SET '$.prerequisites' = '["Intro to Programming"]' FORMAT JSON)
WHERE course_id = 1;
--============================================================================
UPDATE course_metadata
SET meta_data = JSON_TRANSFORM(meta_data, APPEND '$.prerequisites' = '"Discrete Math"' FORMAT JSON)
WHERE course_id = 1;
-- ===========================================================================
UPDATE course_metadata
SET meta_data = JSON_TRANSFORM(meta_data,   
    SET '$.assessment' = '{}' FORMAT JSON CREATE ON MISSING
)
WHERE course_id = 1;
--============================================================================
UPDATE course_metadata
SET meta_data = JSON_TRANSFORM(meta_data,   SET '$.assessment.lab' = 30,
                                            SET '$.assessment.midterm' = 30
)
WHERE course_id = 1;
--===========================================================================
update course_metadata
SET meta_data = JSON_TRANSFORM(meta_data, 
    REMOVE '$.max_students')
WHERE course_id = 1;
-- ==========================================================================
update course_metadata
SET meta_data = JSON_TRANSFORM(meta_data, 
    REMOVE '$.prerequisites[0]')
WHERE course_id = 1;
-- ==========================================================================
SELECT JSON_VALUE(meta_data,'$.language') AS lang
FROM course_metadata
WHERE course_id = 1;
--===========================================================================
SELECT JSON_VALUE(meta_data,'$.tags[0]') AS tags_f
FROM course_metadata
WHERE course_id = 1;
--===========================================================================
SELECT JSON_VALUE(meta_data,'$.assessment.midterm') AS midterm
FROM course_metadata
WHERE course_id = 1;
--===========================================================================
INSERT INTO course_metadata(course_id,meta_data) VALUES (2,'{}');
--===========================================================================
SELECT JSON_QUERY(meta_data,'$.tags') AS TAGS
FROM course_metadata
WHERE course_id = 1;
--===========================================================================
SELECT *
FROM course_metadata
WHERE json_exists(meta_data,'$.tags[0]?(@=="database")');
--==========================================================================
SELECT *
FROM course_metadata
WHERE json_exists(meta_data,'$.assessment?(@.midterm==30)');
--==========================================================================

--===========================================================================
SELECT JSON_VALUE(meta_data,'$.tags[*].count()') AS Tags_number
FROM course_metadata
WHERE course_id = 1;
--===========================================================================
SELECT JSON_SERIALIZE(meta_data PRETTY) AS pretty_json
FROM course_metadata
WHERE course_id = 1;
--===========================================================================
SELECT o.course_id, TBL.*
FROM course_metadata o,
JSON_TABLE(o.meta_data,'$' COLUMNS (
    lang varchar(50) PATH '$.language',
    onl_status varchar(10) PATH '$.online'
)) AS TBL
WHERE course_id = 1;
--===========================================================================
SELECT JSON_OBJECT(
    'course_id' VALUE cm.course_id,
    'course_lang' VALUE JSON_VALUE(cm.meta_data,'$.language')
)
FROM course_metadata cm
WHERE course_id = 1;
--==========================================================================
SELECT JSON_ARRAY(1,2,3);
--===========================================================================
DELETE FROM course_metadata;