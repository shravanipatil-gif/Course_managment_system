const express = require('express')

const {success,error} = require('../utils/apiResponse')
const db = require('../utils/db')
const {authenticate,authorize} = require('../utils/authenticate')

const router = express.Router()

router.get('/', authenticate, authorize('admin'),async (req, res) => {

    try {

        const [activeStaff] = await db.execute("SELECT COUNT(*) AS activeStaff FROM users WHERE status = 'active'")

        const [totalCourses] = await db.execute("SELECT COUNT(*) AS totalCourses FROM courses")

        const [ongoingCourses] = await db.execute("SELECT COUNT(*) AS ongoingCourses FROM courses WHERE status = 'ongoing'")

        const [upcomingCourses] = await db.execute("SELECT COUNT(*) AS upcomingCourses FROM courses WHERE status = 'upcoming'")

        const [totalSchedules] = await db.execute("SELECT COUNT(*) AS totalSchedules FROM schedules")

        const [completedSchedules] = await db.execute("SELECT COUNT(*) AS count FROM schedules WHERE status = 'completed'")

        const [totalLogs] = await db.execute("SELECT COUNT(*) AS count FROM teaching_logs")

        const [pendingLogs] = await db.execute("SELECT COUNT(*) AS count FROM teaching_logs WHERE status = 'pending'")

        const [approvedLogs] = await db.execute("SELECT COUNT(*) AS count FROM teaching_logs WHERE status = 'approved'")

        const [rejectedLogs] = await db.execute("SELECT COUNT(*) AS count FROM teaching_logs WHERE status = 'rejected'")

        const [approvedHours] = await db.execute( `SELECT SUM(hours_completed) AS total FROM teaching_logs WHERE status = 'approved'`)


        res.json(success({
            activeStaff: activeStaff[0],
            totalCourses: totalCourses[0],
            ongoingCourses: ongoingCourses[0],
            upcomingCourses: upcomingCourses[0],
            totalSchedules: totalSchedules[0],
            completedSchedules: completedSchedules[0],
            totalLogs: totalLogs[0],
            pendingLogs: pendingLogs[0],
            approvedLogs: approvedLogs[0],
            rejectedLogs: rejectedLogs[0],
            approvedHours: approvedHours[0]
        }))
    } catch (err) {
        res.json(error(err))
    }
})

module.exports = router