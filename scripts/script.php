<?php

$lang = 'PHP';

// the PHP CLI binary does not send HTTP headers, so we print them ourselves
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