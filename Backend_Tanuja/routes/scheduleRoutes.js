const express = require('express')
const db = require('../utils/dbConnection')
const {success, error} = require('../utils/apiResponse')
const { authenticate, authorize } = require('../utils/authenticate')

const router = express.Router()


router.post("/", authenticate, async(req, res) =>{
    try{
        const sql = "insert into schedules(course_id, module_id, staff_id, schedule_date,start_time, end_time, session_type, topic, status, created_by) values(?,?,?,?,?,?,?,?,?,?)"
    const { course_id, module_id, staff_id, schedule_date,start_time, end_time, session_type, topic,status,created_by} = req.body;
    const[result] = await db.execute(sql, [course_id, module_id, staff_id, schedule_date, start_time, end_time, session_type, topic,status, created_by])
   res.json(success({count:result.affectedRows}))
    }catch (err) {
        res.status(500).json(error(err.message))
    }
    
})


router.get("/all", authenticate, async (req, res) => {
    try {
        const sql = `
            SELECT
                s.schedule_id,
                s.schedule_date,
                s.start_time,
                s.end_time,
                s.session_type,
                s.topic,
                s.status,

                c.course_id,
                c.course_name,

                m.module_id,
                m.module_name,

                u.staff_id,
                u.name AS staff_name,
                u.email AS staff_email,
                u.designation

            FROM schedules s

            INNER JOIN courses c
                ON s.course_id = c.course_id

            INNER JOIN modules m
                ON s.module_id = m.module_id

            INNER JOIN users u
                ON s.staff_id = u.staff_id

            ORDER BY s.schedule_date, s.start_time
        `;

        const [rows] = await db.execute(sql);

        res.json(success(rows));



    } catch (err) {
        res.status(500).json(error(err.message));
    }
});

router.get("/my",authenticate,  async (req, res) => {
    try {
        const sql = "SELECT * FROM schedules"
        const [rows] = await db.execute(sql)
         res.json(success(rows))

    } catch (err) {
        res.status(500).json(error(err.message))
    }
})

router.get("/:schedule_id",authenticate, async(req, res) =>{
    try{
        const sql = "SELECT *From schedules  where schedule_id=?"
    const[rows] = await db.execute(sql, [req.params.schedule_id])
    if(rows[0])
        res.json(success(rows[0]))
    else
        res.json("schedule not found for given scheduleId")
    }catch (err) {
        res.status(500).json(error(err.message))
    }
    
})


router.put("/update/:schedule_id", authenticate, async(req, res) =>{
     try{ 
        const sql = "update schedules set course_id=?, module_id=?, staff_id=?, schedule_date=?, start_time=?, end_time=?, session_type=?, topic=?, status=? where schedule_id=?"
     const {course_id, module_id, staff_id, schedule_date, start_time, end_time, session_type, topic, status} = req.body;
     const[result] = await db.execute(sql, [course_id, module_id, staff_id, schedule_date, start_time, end_time, session_type, topic, status, req.params.schedule_id])
     res.json(success({count:result.affectedRows}))
    }catch (err) {
        res.status(500).json(error(err.message))
    }
   
})

router.delete("/delete/:schedule_id",authenticate, async(req, res) => {
     try{
        const sql = "delete from schedules where schedule_id = ?"
    const [result] = await db.execute(sql, [req.params.schedule_id])
   res.json(success({count:result.affectedRows}))

     }catch (err) {
        res.status(500).json(error(err.message))
    }
    
})



module.exports = router

