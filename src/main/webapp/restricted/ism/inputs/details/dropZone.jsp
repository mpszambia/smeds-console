<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<%@ page language="java" contentType="text/html; charset=ISO-8859-1"
         pageEncoding="ISO-8859-1"%>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Title</title>
    <link rel="STYLESHEET" type="text/css" href="<c:url value="drop-zone/basic.css"/>">
    <link rel="STYLESHEET" type="text/css" href="<c:url value="drop-zone/dropzone.css"/>">
    <script src="<c:url value="/drop-zone/dropzone.js"/>"></script>
</head>
<body ng-controller="FileCtrl" ng-cloak>
<div class="col-xs-6 col-xs-offset-3">
    <div class="well">
        <form action="<c:url value="/upload"/>"
              class="dropzone" dropzone="" id="dropzone">
            <div  class="dz-message needsclick">
            </div>
            <form>
    </div>
</div>
</body>
</html>