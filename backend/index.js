const express = require('express');
const cors = require('cors');
const app = express();
const port = 5000;

const corsOptions = {
  origin: 'http://localhost:3000',
  optionsSuccessStatus: 200,
};

app.use(cors(corsOptions));
app.use(express.json());

app.get('/api', (req, res) => {
  res.json({ message: 'Hello world!' });
});

app.listen(port, () => {
  console.log(`Server berjalan di http://localhost:${port}`);
});
