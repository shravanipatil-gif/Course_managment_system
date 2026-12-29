const express = require('express')
const db = require('../utils/db')
const { success, error } = require('../utils/apiResponse')
const {authenticate , authorize}= require('../utils/authenticate')
const router = express.Router()

router.get("/",authenticate, async (req, res) => {
    const sql = "SELECT * FROM weekly_schedules"
    const [rows] = await db.execute(sql)
    res.json(success(rows))
})

router.get("/:weeklyScheduleId",authenticate, async (req, res) => {
    const sql = `SELECT * FROM weekly_schedules WHERE weekly_schedule_id = ?`
    const [rows] = await db.execute(sql,[req.params.weeklyScheduleId])
    if (rows[0])
        res.json(success(rows[0]))
    else
        res.json(error("Weekly Schedule Not Found"))
})


router.post("/",authenticate, authorize("admin"), async (req, res) => {
    const sql = `INSERT INTO weekly_schedules
        (course_id, module_id, start_date, end_date, working_days,sessions)
        VALUES (?, ?, ?, ?, ?, ?)`

    const {course_id,module_id,start_date,end_date,working_days,sessions} = req.body
    const [result] = await db.execute(sql, [course_id,module_id,start_date,end_date,JSON.stringify(working_days),JSON.stringify(sessions)])

    if (result.affectedRows === 1)
        res.json(success({weekly_schedule_id: result.insertId,course_id, module_id,start_date, end_date,working_days,sessions}))
    else
        res.json(error("Weekly Schedule Not Saved"))
})

router.put("/:weeklyScheduleId",authenticate, authorize("admin"), async (req, res) => {
    const sql = `UPDATE weekly_schedules
                    SET course_id = ?,
                    module_id = ?,
                    start_date = ?,
                    end_date = ?
                    WHERE weekly_schedule_id = ?`

    const {course_id,module_id,start_date,end_date} = req.body
    console.log(sql)
    const [result] = await db.execute(sql, [course_id,module_id,start_date,end_date,req.params.weeklyScheduleId])

    res.json(success({
        count: result.affectedRows
    }))
})

router.delete("/:weeklyScheduleId",authenticate, authorize("admin"), async (req, res) => {
    const sql = `DELETE FROM weekly_schedules WHERE weekly_schedule_id = ?`
    const [result] = await db.execute(
        sql,
        [req.params.weeklyScheduleId]
    )
    res.json(success({
        count: result.affectedRows
    }))
})

module.exports = router;