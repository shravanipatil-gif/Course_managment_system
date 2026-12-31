
const { error } = require('../utils/apiResponse')

function authorize(allowedRoles) {
    return (req, res, next) => {

        // Check user role
        if (!allowedRoles.includes(req.user.role)) {
            return res.status(403).json(
                error('Access denied. You are not authorized.')
            )
        }

        next()
    }
}

module.exports = authorize
