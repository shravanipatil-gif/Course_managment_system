const express = require('express')
const db = require('../utils/db')
const {success, error} = require('../utils/apiResponse')
const {authenticate, authorize} = require('../utils/auth')
const router = express.Router()



router.post("/", authenticate,authorize("admin"),async(req, res)=>{
    const sql="insert into courses(course_name,description, start_date,end_date, total_planned_hours) values(?,?,?,?,?)"
    const {course_name,description, start_date,end_date, total_planned_hours} =req.body
    const [rows]= await db.execute(sql,[course_name,description, start_date,end_date, total_planned_hours])
    if(rows.affectedRows===1)
    res.json(success({course_id:rows.insertId,course_name,description, start_date,end_date,total_planned_hours}))
    else
        res.json(error("Data is not inserted"))
})

router.get("/", async(req, res)=>{
    const sql=" select * from courses"
    const [rows]= await db.execute(sql)

res.json(success(rows))
})

router.get("/:courseid", async(req, res)=>{
    const sql="select * from courses where course_id=?"
    const [rows]= await db.execute(sql,[req.params.courseid])
    if(rows[0]){
        res.json(success(rows[0]))
    }
    else{
        res.json(error("ID not found"))
    }

})

router.put("/:courseid", authenticate,authorize("admin"),async(req, res)=>{
    const sql="update courses set course_name=?,description=?,start_date=?, end_date=?, total_planned_hours=?,status=? where course_id=?"
    const {course_name,description, start_date,end_date, total_planned_hours, status}=req.body
    const [rows]= await db.execute(sql,[course_name,description, start_date,end_date, total_planned_hours, status, req.params.courseid])
    res.json(success({count:rows.affectedRows}))
})

router.delete("/:courseid", authenticate,authorize("admin"),async(req, res)=>{
    const sql="delete from courses where course_id=?"
    const [rows]= await db.execute(sql,[req.params.courseid])
    res.json(success({count:rows.affectedRows}))
})



module.exports = router