const authenticate = require('./middlewares/authenticate')
const express = require('express')
const dotenv = require('dotenv')
const path = require('path')
dotenv.config({ path: path.join(__dirname, '.env') })
console.log('JWT secret loaded:', !!process.env.JWT_SECRET)

const teachingLogsRouter = require('./routes/teaching_logs')
const authRouter = require('./routes/auth')

const app = express()

app.use(express.json())

app.use('/auth', authRouter)
app.use('/logs', authenticate, teachingLogsRouter)

app.listen(process.env.PORT, () => {
    console.log(`Server started at port ${process.env.PORT}`)
})