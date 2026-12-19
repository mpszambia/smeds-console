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

    <link href="<c:url value="/css/schemedashboard/css/lib/chartist/chartist.min.css"/>" rel="stylesheet">
    <link href="<c:url value="/css/schemedashboard/css/lib/owl.carousel.min.css"/>" rel="stylesheet" />
    <link href="<c:url value="/css/schemedashboard/css/lib/owl.theme.default.min.css"/>" rel="stylesheet" />
    <!-- Bootstrap Core CSS -->
    <link href=" <c:url value="/css/schemedashboard/css/lib/bootstrap/bootstrap.min.css"/>" rel="stylesheet">
    <!-- Custom CSS -->
    <link href="<c:url value="/css/schemedashboard/css/helper.css"/>" rel="stylesheet">
    <link href="<c:url value="/css/schemedashboard/css/style.css"/>" rel="stylesheet">
    <!-- HTML5 Shim and Respond.js IE8 support of HTML5 elements and media queries -->
    <!-- WARNING: Respond.js doesn't work if you view the page via file:** -->
    <!--[if lt IE 9]>
    <script src="https:**oss.maxcdn.com/libs/html5shiv/3.7.0/html5shiv.js"></script>
    <script src="https:**oss.maxcdn.com/libs/respond.js/1.4.2/respond.min.js"></script>
    <![endif]-->
</head>

<body >
<sql:setDataSource dataSource="jdbc/ads"/>
<!-- Main wrapper  -->
<div id="main-wrapper">
    <!-- Container fluid  -->
    <div class="container-fluid">
        <!-- Start Page Content -->
<%--<sql:query var="attributeData" >--%>
<%--    SELECT DISTINCT CONCAT(u.firstName,' ',u.lastName) AS inspector , pa.assetReference ,pfa.creationTime--%>
<%--    FROM production_asset_attributes pfa--%>
<%--    LEFT JOIN production_assets pa ON  pa.assetId = pfa.assetId--%>
<%--    LEFT JOIN users u ON  u.userId = pfa.createdBy--%>
<%--    WHERE pfa.assetId = ?--%>
<%--    <sql:param value="${param.assetId}" />--%>
<%--</sql:query>--%>
<%--<c:forEach items="${attributeData.rows}" var="attributeDatas">--%>
        <div class="row">
            <div class="col-md-3">
                <div class="card bg-success p-20">
                    <div class="media widget-ten">
                        <div class="media-left meida media-middle">
                            <span><i class="ti-bag f-s-40"></i></span>
                        </div>
                        <div class="media-body media-text-right">
                            <h2 class="color-white">370</h2>
                            <p class="m-b-0">Farmers</p>
                        </div>
                    </div>
                </div>
            </div>
            <div class="col-md-3">
                <div class="card bg-success p-20">
                    <div class="media widget-ten">
                        <div class="media-left meida media-middle">
                            <span><i class="ti-comment f-s-40"></i></span>
                        </div>
                        <div class="media-body media-text-right">
                            <h2 class="color-white">K278</h2>
                            <p class="m-b-0">Revenue</p>
                        </div>
                    </div>
                </div>
            </div>
            <div class="col-md-3">
                <div class="card bg-success p-20">
                    <div class="media widget-ten">
                        <div class="media-left meida media-middle">
                            <span><i class="ti-vector f-s-40"></i></span>
                        </div>
                        <div class="media-body media-text-right">
                            <h2 class="color-white">27647</h2>
                            <p class="m-b-0">Liters Collected</p>
                        </div>
                    </div>
                </div>
            </div>
            <div class="col-md-3">
                <div class="card bg-success p-20">
                    <div class="media widget-ten">
                        <div class="media-left meida media-middle">
                            <span><i class="ti-location-pin f-s-40"></i></span>
                        </div>
                        <div class="media-body media-text-right">
                            <h2 class="color-white">278</h2>
                            <p class="m-b-0">Liters This Month</p>
                        </div>
                    </div>
                </div>
            </div>
        <%-- </c:forEach>--%>
        </div>

        <div class="row">
            <div class="col-lg-12">
                <div class="card">
                    <div class="card-block">
                        <h4 class="card-title">Milk Collection Per Day</h4>
                        <div class="ct-svg-chart" style="height:420px"></div>
                    </div>
                </div>
            </div>
            <!-- /# column -->

        </div>
        <div class="row">
            <div class="col-lg-12">
                <sql:query var="coorperativeData" >
                    SELECT l.locationId, l.locationName, o.organizationName, l.locationType, t.townName,l.active
                    FROM scheme_locations sl, locations l, towns t, organizations o
                    WHERE sl.schemeId =  ?
                    AND sl.locationId = l.locationId
                    AND l.townId = t.townId
                    AND o.organizationId = l.parentOrganizationId
                    <sql:param value="4" />
                </sql:query>

                <div class="card">
                    <div class="card-title">
                        <h4>Milk collection Per District</h4>
                    </div>
                    <div class="card-body">
                        <div class="table-responsive">
                            <table class="table table-hover ">
                                <thead>
                                <tr>
                                    <th>District</th>
                                    <th>Location Name</th>
                                    <th>Liters</th>
                                </tr>
                                </thead>
                                <c:forEach items="${coorperativeData.rows}" var="coorperativeDatas">

                                    <tbody>
                                    <tr>
                                        <td><c:out value="${coorperativeDatas.townName}"/></td>
                                        <td><c:out value="${coorperativeDatas.locationName}"/></td>
                                        <td><c:out value="${coorperativeDatas.active}"/></td>
                                    </tr>
                                    </tbody>
                                </c:forEach>
                            </table>
                        </div>
                    </div>
                </div>
            </div>

        </div>

        <div class="row">
            <div class="col-lg-6">
                <div class="card nestable-cart">
                    <div class="card-title">
                        <h4>Zambia Map</h4>
                    </div>
                    <div class="datamap">
                        <div id="world-datamap"></div>
                    </div>
                </div>
            </div>
            <div class="col-lg-6">
                <div class="card">
                    <div class="card-title">
                        <h4>Milk collection Per Week</h4>
                    </div>
                    <div class="sales-chart">
                        <div class="ct-bar-chart" style="height:350px"></div>
                    </div>
                </div>
            </div>
        </div>




<script type="text/javascript" src="<c:url value="/css/schemedashboard/js/lib/jquery/jquery.min.js"/>"></script>
<script type="text/javascript" src="<c:url value="/css/schemedashboard/js/lib/bootstrap/js/popper.min.js"/>"></script>
<script type="text/javascript" src="<c:url value="/css/schemedashboard/js/lib/bootstrap/js/bootstrap.min.js"/>"></script>
<script type="text/javascript" src="<c:url value="/css/schemedashboard/js/jquery.slimscroll.js"/>"></script>
<script type="text/javascript" src="<c:url value="/css/schemedashboard/js/sidebarmenu.js"/>"></script>
<script type="text/javascript" src="<c:url value="/css/schemedashboard/js/lib/sticky-kit-master/dist/sticky-kit.min.js"/>"></script>
<script type="text/javascript" src="<c:url value="/css/schemedashboard/js/lib/datamap/d3.min.js"/>"></script>
<script type="text/javascript" src="<c:url value="/css/schemedashboard/js/lib/datamap/topojson.js"/>"></script>
<script type="text/javascript" src="<c:url value="/css/schemedashboard/js/lib/datamap/datamaps.world.min.js"/>"></script>
<script type="text/javascript" src="<c:url value="/css/schemedashboard/js/lib/datamap/datamap-init.js"/>"></script>
<script type="text/javascript" src="<c:url value="/css/schemedashboard/js/lib/weather/jquery.simpleWeather.min.js"/>"></script>
<script type="text/javascript" src="<c:url value="/css/schemedashboard/js/lib/weather/weather-init.js"/>"></script>
<script type="text/javascript" src="<c:url value="/css/schemedashboard/js/lib/owl-carousel/owl.carousel-init.js"/>"></script>
<script type="text/javascript" src="<c:url value="/css/schemedashboard/js/lib/chartist/chartist.min.js"/>"></script>
<script type="text/javascript" src="<c:url value="/css/schemedashboard/js/lib/chartist/chartist-plugin-tooltip.min.js"/>"></script>
<script type="text/javascript" src="<c:url value="/css/schemedashboard/js/lib/chartist/chartist-init.js"/>"></script>
</body>

</html>
