const express = require('express')
const dotenv = require('dotenv')
dotenv.config()
const staffRouter = require('./staff')
const coursesRouter = require('./courses')

const app = express()
app.use(express.json())
app.use("/staff", staffRouter)
app.use("/courses", coursesRouter)

app.listen(process.env.PORT, (err) => {
    console.log(`Server started at port ${process.env.PORT}`)
})
