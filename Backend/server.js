const express = require('express')
const dotenv = require('dotenv')
dotenv.config()
const { success, error } = require('./utils/apiResponse')

const weeklyScheduleRouter = require('./routes/weeklySchedule')
const staffDashboardRouter = require('./routes/staffDashboard')
const adminDashboardRouter = require('./routes/adminDashboard')
const serverCheckRouter = require('./routes/serverCheck')
const authRouter = require('./routes/auth')

const app = express()

app.use(express.json())

app.use('/schedule/weekly', weeklyScheduleRouter)
app.use('/staff/dashboard', staffDashboardRouter)
app.use('/admin', adminDashboardRouter)
app.use('/test',serverCheckRouter)
app.use('/auth', authRouter)

app.use((err, req, res, next) => {
    console.log("ERROR:", err)
    res.json(error(err.message))
})


app.listen(process.env.PORT, (err) => {
    console.log(`Server started at port ${process.env.PORT}`)
})