const express = require('express')
const db = require('../utils/db')
const { success, error } = require('../utils/apiResponse')
const jwt=require('jsonwebtoken')
require('dotenv').config()
const {authenticate, authorize} = require('../utils/auth')
const bcrypt = require('bcrypt')
const router = express.Router()

router.post("/signin", async(req, res)=>{
    const{email, password} = req.body
    const sql="select * from users where email=?"
    const [rows] = await db.execute(sql,[email])
    if(rows.length == 0){
        res.json(error("Invalid email or password"))
        return
    }

   const user = rows[0]
    const encPasswd = user.password // from db
    const isMatched = await bcrypt.compare(password, encPasswd)
 if (isMatched) {
    const token = jwt.sign({ user_id: user.staff_id, role: user.role }, process.env.JWT_SECRET)
    res.json(success({ token, user_id: user.staff_id, user_name: user.user_name, email: user.email }))
} 
else {
    res.json(error("Invalid email or password"))
}
})

router.patch("/changepasswd/:newpasswd", authenticate, authorize("admin"), async(req, res) => {
    const sql = "UPDATE users SET password=? WHERE staff_id=?"
    
    const encPasswd = await bcrypt.hash(req.params.newpasswd, 10)
    const [results] = await db.execute(sql, [ encPasswd,req.user.user_id])
    res.json(success(`Password changed: ${results.affectedRows}`))
})

router.get("/profile", authenticate, async(req, res) => {
    const sql = "SELECT * FROM users WHERE staff_id=?"
    const [rows] = await db.execute(sql, [req.user.user_id])
    const user = {...rows[0], password: "*********"}
    //delete user["passwd"]
    res.json(user)
})


router.post("/", authenticate,authorize("admin"),async (req, res) => {
    const sql = "insert into users (name, email, password, phone, designation) values(?,?,?,?,?)"
    const { name, email, password, phone, designation } = req.body
     //const encPasswd = await bcrypt.hash(password, 10)
    const [rows] = await db.execute(sql, [name, email, password, phone, designation])
    if (rows.affectedRows === 1) {
        res.json(success({ staff_id: rows.insertId, name, email, password, phone, designation }))
    }
    else {
        res.json(error("Data is not inserted"))
    }

})

router.get("/", authenticate,authorize("admin"),async (req, res) => {
    const sql = "select * from users"
    const [rows] = await db.execute(sql)
    res.json(rows)
})

router.get("/:staffid", authenticate,authorize("admin"),async (req, res) => {
    const sql = "select * from users where staff_id=?"
    const [rows] = await db.execute(sql, [req.params.staffid])

    if (rows[0]) {
        res.json(success(rows[0]))
    }
    else {
        res.json(error("ID not found"))
    }
})

    router.put("/:staffid", authenticate,authorize("admin"),async(req, res)=>{
        const sql="update users set name=?, email=?, phone=?, designation=? where staff_id=?"
        const {name, email, phone, designation} =req.body
        const [rows] = await db.execute(sql,[name, email, phone, designation, req.params.staffid])
        res.json(success({count:rows.affectedRows}))
    })

    router.delete("/:staffid", authenticate,authorize("admin"),async(req, res)=>{
        const sql="delete from users where staff_id=?"
        const [rows]= await db.execute(sql,[req.params.staffid])
        res.json(success({count:rows.affectedRows}))
    })

  


module.exports = router
