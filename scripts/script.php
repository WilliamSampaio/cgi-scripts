<?php

$lang = 'PHP';

// o binário CLI do PHP não envia cabeçalhos HTTP: é preciso imprimi-los manualmente
echo "Content-Type: text/html\n\n";

?>
<html>

<head>
    <title><?= $lang ?></title>
</head>

<body>
    <h1>Hello world!</h1>
    <p>I am a <?= $lang ?> Script ;)</p>
</body>

</html>