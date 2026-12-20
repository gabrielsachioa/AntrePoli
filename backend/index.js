const express = require('express');
const app = express();
const port = 5000;

app.get('/', (req, res) => {
  res.send('Halo dari Express!');
});

app.listen(port, () => {
  console.log(`Server berjalan di http://localhost:${port}`);
});
