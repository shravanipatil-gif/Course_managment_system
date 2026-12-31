const authorize = require('../middlewares/authorize')
const express = require('express')
const db = require('../utils/dbConnection')
const {success, error} = require('../utils/apiResponse')

const router = express.Router()


// 1. API to add teaching log
// POST /logs/add

router.post("/add", async (req, res) => {

    const sql = `INSERT INTO teaching_logs
    (schedule_id, staff_id, topics_covered, actual_start_time,
    actual_end_time, hours_completed, remarks)
    VALUES (?, ?, ?, ?, ?, ?, ?)`

    const {schedule_id, topics_covered, actual_start_time,
    actual_end_time, hours_completed, remarks} = req.body

    const staff_id = req.user.staff_id

    const [result] = await db.execute(sql, [
        schedule_id, staff_id, topics_covered, actual_start_time,
        actual_end_time, hours_completed, remarks
    ])

    if(result.affectedRows === 1)
        res.json(success("Teaching log added successfully"))
    else
        res.json(error("Teaching log not added"))
})


// 2. API to display teaching logs of a particular staff
// GET /logs/my/:staffid

router.get("/my/:staffid", async (req, res) => {

    const staffid = req.user.role === 'admin'
        ? req.params.staffid
        : req.user.staff_id

    const sql = "SELECT * FROM teaching_logs WHERE staff_id=?"

    const [rows] = await db.execute(sql, [staffid])

    res.json(success(rows))
})


// 3. API to display all teaching logs
// GET /logs/all

router.get("/all", authorize(['admin']), async (req, res) => {

    const sql = "SELECT * FROM teaching_logs"

    const [rows] = await db.execute(sql)

    res.json(success(rows))
})


// 4. API to display teaching log using its id
// GET /logs/:logid
router.get("/:logid", async (req, res) => {

    let sql = "SELECT * FROM teaching_logs WHERE log_id=?"

    let params = [req.params.logid]

    if (req.user.role !== 'admin') {
        sql += " AND staff_id=?"
        params.push(req.user.staff_id)
    }

    const [rows] = await db.execute(sql, params)

    if (rows[0])
        res.json(success(rows[0]))
    else
        res.json(error("Teaching log Not Found"))
})


// 5. API to update teaching log
// PUT /logs/:logid

router.put("/:logid", async (req, res) => {

    const sql = `UPDATE teaching_logs
        SET topics_covered=?, actual_start_time=?,
        actual_end_time=?, hours_completed=?, remarks=?,
        status='pending', rejection_reason=NULL,
        reviewed_by=NULL, reviewed_at=NULL
        WHERE log_id=? AND staff_id=?
        AND status IN ('pending','rejected')`

    const {topics_covered, actual_start_time, actual_end_time,
        hours_completed, remarks} = req.body

    const [result] = await db.execute(sql, [
        topics_covered, actual_start_time,
        actual_end_time, hours_completed, remarks,
        req.params.logid, req.user.staff_id
    ])

    if (result.affectedRows === 1)
        res.json(success("Teaching log Updated"))
    else
        res.json(error("Teaching log Not Updated"))
})

// 6. API to delete teaching log
// DELETE /logs/:logid

router.delete("/:logid", async (req, res) => {

    const sql = `DELETE FROM teaching_logs
        WHERE log_id=?
        AND staff_id=?
        AND status IN ('pending','rejected')`

    const [result] = await db.execute(sql, [
        req.params.logid,
        req.user.staff_id
    ])

    if (result.affectedRows === 1) {
        res.json(success("Teaching log Deleted"))
    }
    else {
        res.json(error("Teaching log Not Deleted"))
    }
})


// 7. API to approve or reject teaching log
// PUT /logs/:logid/review

router.put("/:logid/review", authorize(['admin']), async (req, res) => {
    const sql = `UPDATE teaching_logs
        SET status=?, rejection_reason=?, reviewed_by=?, reviewed_at=NOW()
        WHERE log_id=? AND status='pending'`

    const {status, rejection_reason} = req.body
    const reviewed_by = req.user.staff_id

    if(status !== 'approved' && status !== 'rejected')
        return res.json(error("Status must be approved or rejected"))

    if(status === 'rejected' && !rejection_reason)
        return res.json(error("Rejection reason is required"))

    const [result] = await db.execute(sql, [
        status,
        status === 'rejected' ? rejection_reason : null,
        reviewed_by,
        req.params.logid
    ])

    if(result.affectedRows === 1) {

        // Get schedule ID of the reviewed log
        const [rows] = await db.execute(
            "SELECT schedule_id FROM teaching_logs WHERE log_id=?",
            [req.params.logid]
        )

        // If all logs of that schedule are approved, complete schedule
        if(status === 'approved') {

            const [logs] = await db.execute(
                `SELECT COUNT(*) AS total,
                SUM(status='approved') AS approved
                FROM teaching_logs WHERE schedule_id=?`,
                [rows[0].schedule_id]
            )

            if(Number(logs[0].total) === Number(logs[0].approved)) {

                await db.execute(
                    "UPDATE schedules SET status='completed' WHERE schedule_id=?",
                    [rows[0].schedule_id]
                )
            }
        }

        res.json(success("Teaching log reviewed successfully"))
    }
    else
        res.json(error("Teaching log Not Reviewed"))
})


module.exports = router