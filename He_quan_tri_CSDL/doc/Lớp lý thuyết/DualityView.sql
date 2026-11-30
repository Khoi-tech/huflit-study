select course_id,course_code,course_name,credits,dept_id,prof_id,max_seats  
from courses;
-- ========================================================================
-- Truy vấn bảng ở dạng JSON
select json_object(
    'course_id'     : c.course_id,
    'course_name'   : c.course_name,
    'course_code'   : c.course_code,
    'credits'       : c.credits,
    'dept_id'       : c.dept_id,
    'prof_id'       : c.prof_id,
    'max_seats'     : c.max_seats
)
from courses c;
--=============================================
select json_object(
    'course_id'     : c.course_id,
    'course_name'   : c.course_name,
    'credits'       : c.credits,
    'max_seats'     : c.max_seats,
    'dept_name'     : d.dept_name    
)
from courses c
join departments d on d.dept_id=c.dept_id;
--=============================================
CREATE TABLE course_metadata (
  meta_id     NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  course_id   NUMBER,
  meta_data   JSON NOT NULL -- Thông tin lưu trữ bằng JSON
);
--=============================================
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
--============================================
select * from course_metadata;
--===========================================
select json_object(
    'course_id'     : c.course_id,
    'course_name'   : c.course_name,
    'max_seats'     : c.max_seats,
    'dept_name'     : d.dept_name,
    'course_lang'   : JSON_VALUE(cm.meta_data,'$.language')
)
from courses c
join departments d on d.dept_id=c.dept_id
join course_metadata cm on cm.course_id=c.course_id;
--===========================================
select json_object(
    'course_id'     : c.course_id,
    'course_name'   : c.course_name,
    'course_meta'   : json_object (
        'max_seats'     : c.max_seats,
        'dept_name'     : d.dept_name,
        'course_lang'   : JSON_VALUE(cm.meta_data,'$.language')
    )     
)
from courses c
join departments d on d.dept_id=c.dept_id
join course_metadata cm on cm.course_id=c.course_id;
--===========================================
select json_object(
    'course_id'     : c.course_id,
    'course_name'   : c.course_name,
    'prof_list' :   (select JSON_ARRAYAGG(p.full_name) from professors p where p.professor_id <3)   
)
from courses c;
--===========================================
create or replace json relational duality view dv_view01 as
select json_object(
    '_id'           : c.course_id,
    --'course_id'     : c.course_id,
    'course_name'   : c.course_name,
    'credits'       : c.credits,
    'max_seats'     : c.max_seats    
)
from courses c;
--===========================================
select * from dv_view01;
--===========================================
select  json_value(dv.data,'$._id') AS id,
        json_value(dv.data,'$.course_name') AS course_name,
        json_value(dv.data,'$.credits') AS credits,
        json_value(dv.data,'$.max_seats') AS max_seats
from dv_view01 dv;
--===========================================
create or replace json relational duality view dv_view01 as
select json_object(
    '_id'           : c.course_id,
    --'course_id'     : c.course_id,
    'course_name'   : c.course_name,
    'credits'       : c.credits,
    'max_seats'     : c.max_seats    
)
from courses c WITH INSERT;
--===========================================
insert into dv_view01
values ( json_object('course_name':'Hệ quản trị CSDL','credits':4,'max_seats':80));
--===========================================
select * from courses;
--===========================================
create or replace json relational duality view dv_view01 as
select json_object(
    '_id'           : c.course_id,
    'course_code'   : c.course_code,
    'dept_id'       : c.dept_id,
    'prof_id'       : c.prof_id     
)
from courses c WITH UPDATE;
--==========================================
update dv_view01
set data = JSON_TRANSFORM(data, 
            SET '$.course_code'='CN05',
            SET '$.dept_id'=1,
            SET '$.prof_id'=1
)
where JSON_VALUE(data, '$._id') = 9;
--==========================================
select * from courses;
--===========================================
create or replace json relational duality view dv_view01 as
select json_object(
    '_id': c.course_code   
)
from courses c WITH DELETE;
--==========================================
delete from dv_view01
where JSON_VALUE(data, '$._id') = 'CN05';
--==========================================
create or replace json relational duality view dv_view01 as
select json_object(
    '_id'           :d.dept_id,
    'dept_name'     :d.dept_name,
    'list_course'   : [
        select json_object(
            '_id'           :c.course_id,
            'course_name'   :c.course_name,
            'credits'       : c.credits,
            'max_seat'      : c.max_seats
        )
        from courses c with insert
        where c.dept_id=d.dept_id
    ]
)
from departments d with update;
--===========================================
-- Xem dữ liệu
select  JSON_VALUE(data,'$._id') AS dept_id,
        JSON_VALUE(data,'$.dept_name') AS dept_name,
        JSON_QUERY(data,'$.list_course') AS list_course
from dv_view01;
--===========================================
update dv_view01
set data = JSON_TRANSFORM(data, 
        APPEND '$.list_course'=json_object(
        'course_name'   : 'Hệ quản trị Cơ sở dữ liệu',
        'credits'       : 4,
        'max_seat'      : 80
       ) )
where json_value(data,'$._id')=1;
--==========================================
update dv_view01
set data = JSON_TRANSFORM (data, SET '$.dept_name' = 'Thương mại điện tử')
where json_value(data,'$.dept_name')='Marketing';
--=========================================
update dv_view01
set data = JSON_TRANSFORM(data,
    REMOVE '$.list_course[0]'
)
where json_value(data,'$._id')=1;