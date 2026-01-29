const express = require('express');
const app = express();
const PORT = 5000;

app.use(require('cors')());
app.use(require('express').json());

app.get('/api/bookings', (req, res) => {
    console.log('GET /api/bookings called');
    res.json({success: true, message: 'It works!'});
});

app.listen(PORT, () => {
    console.log('Test server on port', PORT);
});