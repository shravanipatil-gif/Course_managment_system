
const express = require('express')

// Import database connection
const db = require('../utils/dbConnection')

// Import API response functions
const { success, error } = require('../utils/apiResponse')

// Import authentication middleware
const { authenticate, authorize } = require('../utils/authenticate')

const router = express.Router()


// INSERT MODULE
router.post("/", authenticate, async (req, res) => {
    try {
        const sql = `
            INSERT INTO modules
            (course_id, module_name, description, planned_hours, status)
            VALUES (?, ?, ?, ?, ?)
        `

        const {
            course_id,
            module_name,
            description,
            planned_hours,
            status
        } = req.body

        const [result] = await db.execute(sql, [
            course_id,
            module_name,
            description,
            planned_hours,
            status
        ])

        res.json(success({ count: result.affectedRows }))

    } catch (err) {
        res.status(500).json(error(err.message))
    }
})


// GET MODULES BY COURSE ID
router.get("/course/:course_id", authenticate, async (req, res) => {
    try {
        const sql = "SELECT * FROM modules WHERE course_id = ?"

        const [rows] = await db.execute(sql, [
            req.params.course_id
        ])

        res.json(success(rows))

    } catch (err) {
        res.status(500).json(error(err.message))
    }
})


// GET MODULE BY MODULE ID
router.get("/:module_id", authenticate, async (req, res) => {
    try {
        const sql = "SELECT * FROM modules WHERE module_id = ?"

        const [rows] = await db.execute(sql, [
            req.params.module_id
        ])

        if (rows.length > 0) {
            res.json(success(rows[0]))
        } else {
            res.status(404).json(error("Module not found"))
        }

    } catch (err) {
        res.status(500).json(error(err.message))
    }
})


// UPDATE MODULE
router.put("/:module_id", authenticate, async (req, res) => {
    try {
        const sql = `
            UPDATE modules
            SET module_name = ?,
                description = ?,
                planned_hours = ?,
                status = ?
            WHERE module_id = ?
        `

        const {
            module_name,
            description,
            planned_hours,
            status
        } = req.body

        const [result] = await db.execute(sql, [
            module_name,
            description,
            planned_hours,
            status,
            req.params.module_id
        ])

        res.json(success({ count: result.affectedRows }))

    } catch (err) {
        res.status(500).json(error(err.message))
    }
})


// DELETE MODULE
router.delete("/:module_id", authenticate, async (req, res) => {
    try {
        const sql = "DELETE FROM modules WHERE module_id = ?"

        const [result] = await db.execute(sql, [
            req.params.module_id
        ])

        if (result.affectedRows === 0) {
            return res.status(404).json(error("Module not found"))
        }

        res.json(success({ count: result.affectedRows }))

    } catch (err) {

        if (err.code === 'ER_ROW_IS_REFERENCED_2') {
            return res.status(409).json(
                error("Cannot delete module. Schedules are assigned to this module.")
            )
        }

        res.status(500).json(error(err.message))
    }
})


module.exports = router
