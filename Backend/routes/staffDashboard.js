const express = require('express')
const db = require('../utils/db')
const { success, error } = require('../utils/apiResponse')
const {authenticate, authorize} = require('../utils/authenticate')

const router = express.Router()


router.get('/:staffId', authenticate, authorize("staff"), async (req, res) => {
        try{

        const {staffId} = req.params

        //  enum('scheduled','completed','missed','cancelled')

        const [schedules] = await db.execute("SELECT count(*) AS Totalschedules FROM schedules WHERE staff_id = ?",[staffId])

        const [completedSchedules] = await db.execute("SELECT count(*) AS completedSchedules FROM schedules WHERE status = 'completed' AND staff_id = ?",[staffId])

        const [scheduledSchedules] = await db.execute("SELECT count(*) AS scheduledSchedules FROM schedules WHERE status = 'scheduled' AND staff_id = ?",[staffId])

        const [missedSchedules] = await db.execute("SELECT count(*) AS missedSchedules FROM schedules WHERE status = 'missed' AND staff_id = ?",[staffId])

        const [cancelledSchedules] = await db.execute("SELECT count(*) AS cancelledSchedules FROM schedules WHERE status = 'cancelled' AND staff_id = ?",[staffId])


        const [totalLogs] = await db.execute("SELECT COUNT(*) AS TotalLogs FROM teaching_logs WHERE staff_id = ?",[staffId])

        const [pendingLogs] = await db.execute("SELECT COUNT(*) AS PendingLogs FROM teaching_logs WHERE status = 'pending'AND staff_id = ?",[staffId])

        const [approvedLogs] = await db.execute("SELECT COUNT(*) AS ApprovedLogs FROM teaching_logs WHERE status = 'approved' AND staff_id = ?",[staffId])

        const [rejectedLogs] = await db.execute("SELECT COUNT(*) AS RejectedLogsS FROM teaching_logs WHERE status = 'rejected' AND staff_id = ?",[staffId])


        const [approvedHours] = await db.execute("SELECT SUM(hours_completed) AS total FROM teaching_logs WHERE status = 'approved' AND staff_id = ?",[staffId])


        res.json(success({
            schedules : schedules[0],
            completedSchedules : completedSchedules[0],
            scheduledSchedules : scheduledSchedules[0],
            missedSchedules : missedSchedules[0],
            cancelledSchedules : cancelledSchedules[0],
            totalLogs : totalLogs[0],
            pendingLogs : pendingLogs[0],
            approvedLogs : approvedLogs[0],
            rejectedLogs : rejectedLogs[0],
            approvedHours : approvedHours[0]

        }))

    } catch(err){

        res.json(error(err))
    }

})

module.exports = router