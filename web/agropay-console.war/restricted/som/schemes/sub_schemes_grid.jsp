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
    <title>Ela - Bootstrap Admin Dashboard Template</title>


    <script src="<c:url value="/javascript/scripts.js" />"></script>
    <script src="<c:url value="/javascript/ajax-script.js" />"></script>

    <!--Comparison Resources -->
    <script src="<c:url value="/javascript/amcharts/core.js"/>"></script>
    <script src="<c:url value="/javascript/amcharts/charts.js"/>"></script>
    <script src="<c:url value="/javascript/amcharts/animated.js"/>"></script>
    <script src="<c:url value="/javascript/amcharts/spiritedaway.js"/>"></script>
    <!-- HTML5 Shim and Respond.js IE8 support of HTML5 elements and media queries -->
    <!-- WARNING: Respond.js doesn't work if you view the page via file:** -->
    <!--[if lt IE 9]>
    <script src="https:**oss.maxcdn.com/libs/html5shiv/3.7.0/html5shiv.js"></script>
    <script src="https:**oss.maxcdn.com/libs/respond.js/1.4.2/respond.min.js"></script>
    <![endif]-->
    <style>
        #breadChart {
            width: 100%;
            margin-left: 50px;
            height: 250px;
        }
        .makeDivScroll {
            height:250px;
            overflow-y: scroll;
        }

        .anyClassScroll {
            height:250px;
            overflow-x: scroll;
        }

        #portfolio {
            background-color: #EFF0F0;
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
<label for="schemeData">Select Scheme:</label>
<select
        id="schemeData"
        name="schemeData"
        class="textfield_effect"
        onchange=displaySchemeDetails();
>
    <option>Dropdown List</option>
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
