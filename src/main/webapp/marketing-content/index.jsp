<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!doctype html>
<html lang="en">
  <head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>SMEDS — Inputs. Finance. Services. Markets.</title>
    <meta
      name="description"
      content="SMEDS connects smallholder farmers and agri-businesses to quality inputs, flexible finance, expert advisory, and direct market access — all in one platform."
    />
    <link rel="shortcut icon" href="<c:url value="/images/icons/icon-image-rounded-transparent.ico"/>">
    <link rel="icon" type="image/x-icon" href="<c:url value="/images/icons/icon-image-rounded-transparent.ico"/>">

    <link rel="preconnect" href="https://fonts.googleapis.com" />
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin />
    <link
      href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:ital,wght@0,200..800;1,200..800&family=Geist+Mono:wght@100..900&display=swap"
      rel="stylesheet"
    />

    <script>
      try {
        const stored = localStorage.getItem("theme");
        const prefersDark = window.matchMedia("(prefers-color-scheme: dark)").matches;
        const theme = stored || (prefersDark ? "dark" : "dark");
        document.documentElement.classList.add(theme);
      } catch (e) {
        document.documentElement.classList.add("dark");
      }
    </script>
    <script type="module" crossorigin src="<c:url value="/marketing-content/assets/index-C2816cZm.js"/>"></script>
    <link rel="stylesheet" crossorigin href="<c:url value="/marketing-content/assets/index-Cju05zDO.css"/>">
  </head>
  <body>
    <div id="root"></div>
  </body>
</html>
