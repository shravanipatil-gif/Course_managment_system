const express = require('express')
const db = require('../utils/db')
const { success, error } = require('../utils/apiResponse')

const router = express.Router()

router.post("/", async (req, res) => {
    const sql = "insert into users (name, email, password, phone, designation) values(?,?,?,?,?)"
    const { name, email, password, phone, designation } = req.body
    const [rows] = await db.execute(sql, [name, email, password, phone, designation])
    if (rows.affectedRows === 1) {
        res.json(success({ staff_id: rows.insertId, name, email, password, phone, designation }))
    }
    else {
        res.json(error("Data is not inserted"))
    }

})

router.get("/", async (req, res) => {
    const sql = "select * from users"
    const [rows] = await db.execute(sql)
    res.json(rows)
})

router.get("/:staffid", async (req, res) => {
    const sql = "select * from users where staff_id=?"
    const [rows] = await db.execute(sql, [req.params.staffid])

    if (rows[0]) {
        res.json(success(rows[0]))
    }
    else {
        res.json(error("ID not found"))
    }
})

    router.put("/:staffid", async(req, res)=>{
        const sql="update users set name=?, email=?, phone=?, designation=? where staff_id=?"
        const {name, email, phone, designation} =req.body
        const [rows] = await db.execute(sql,[name, email, phone, designation, req.params.staffid])
        res.json(success({count:rows.affectedRows}))
    })

    router.delete("/:staffid", async(req, res)=>{
        const sql="delete from users where staff_id=?"
        const [rows]= await db.execute(sql,[req.params.staffid])
        res.json(success({count:rows.affectedRows}))
    })

  


module.exports = router
