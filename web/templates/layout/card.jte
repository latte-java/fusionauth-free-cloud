@param String pageTitle
@param gg.jte.Content content

<!DOCTYPE html>
<html lang="en" class="h-full">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0, shrink-to-fit=no">
  <title>${pageTitle} - FusionAuth Free Cloud</title>
  <meta name="robots" content="noindex">
  <link rel="icon" type="image/png" sizes="32x32" href="/static/images/favicon-32x32.png">
  <link rel="stylesheet" href="/static/css/fontawesome-6.7.2.min.css">
  <link rel="stylesheet" href="/static/css/style.css">
  <link rel="stylesheet" href="/static/css/account.css">
  <script src="/static/js/DeploymentProgress-0.1.0.js"></script>
</head>
<body class="bg-login h-full text-gray-700">
<main class="card-page h-full grid grid-cols-1 place-items-center">
  <section class="bg-white rounded-md shadow-panel w-full md:w-[420px]">
    <div class="p-12">
      <img src="/static/images/icon.svg" class="mb-5 mx-auto w-24" alt="FusionAuth Icon">
      ${content}
    </div>
  </section>
</main>
</body>
</html>
