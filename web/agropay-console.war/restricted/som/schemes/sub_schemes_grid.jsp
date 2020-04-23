<%@ page contentType="text/html" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix = "fmt" uri = "http://java.sun.com/jsp/jstl/fmt" %>
<html lang="en">
<head>
    <meta charset="utf-8">
    <meta http-equiv="X-UA-Compatible" content="IE=edge">
    <!-- Tell the browser to be responsive to screen width -->
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <meta name="description" content="">
    <meta name="author" content="">
    <!-- Favicon icon -->
    <link rel="icon" type="image/png" sizes="16x16" href="images/favicon.png">
    <title> </title>
    <style>
        body{
            background-color: #cceaed;
        }
        .box {
            width: 220px;
            height: 32px;
            border: 1px solid #999;
            font-size: 15px;
            color: #000000;
            background-color: #cceaed;
            border-radius: 5px;
            box-shadow: 4px 4px #ccc;
        }
    </style>
</head>

<body onload="loadCharts();">
<sql:setDataSource dataSource="jdbc/ads"/>
<sql:query var="schemeData" >
    SELECT sc.* , o.organizationCode, o.organizationName
    FROM schemes sc, organizations o
    WHERE sc.schemeOwnerId = o.organizationId
    AND sc.active = TRUE
</sql:query>
<select class="box"
        id="schemeData"
        name="schemeData"
        onchange=displaySchemeDetails();>
    <option selected>Select Scheme</option>
    <c:forEach items="${schemeData.rows}" var="schemeDatas">
        <option  value="${schemeDatas.schemeId}" >${schemeDatas.schemeName}</option>
    </c:forEach>
</select>

</body>
<script>
    function displaySchemeDetails() {
        var schemeId = document.getElementById("schemeData").value;
        parent.displaySchemeDetails(schemeId);
    }
</script>
</html>
