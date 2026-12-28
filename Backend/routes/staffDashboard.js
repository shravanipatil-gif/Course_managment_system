const express = require('express')
const db = require('../utils/db')
const { success, error } = require('../utils/apiResponse')

const router = express.Router()


router.get('/:staffId', async (req, res) => {

    const sql = `
        SELECT
            COUNT(*) AS total_lectures,
            SUM(CASE
                WHEN schedule_date = CURDATE()
                THEN 1 ELSE 0
            END) AS today_lectures,
            SUM(CASE
                WHEN schedule_date > CURDATE()
                THEN 1 ELSE 0
            END) AS upcoming_lectures
        FROM schedules
        WHERE staff_id = ?
    `

    const [rows] = await db.execute(sql, [req.params.staffId])

    res.json(success(rows[0]))
})


router.get('/:staffId/schedule', async (req, res) => {

    const sql = `
        SELECT *
        FROM schedules
        WHERE staff_id = ?
        ORDER BY schedule_date, start_time
    `

    const [rows] = await db.execute(sql,[req.params.staffId])

    if (rows.length > 0)
        res.json(success(rows))
    else
        res.json(error("Staff Schedule Not Found"))
})


module.exports = router