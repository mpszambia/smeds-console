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
    <title>Scheme</title>
    <script src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
    <script src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>
    <script src="<c:url value="/dhtmlx/codebase/dhtmlxcontainer.js"/>"></script>

    <script src="<c:url value="/dhtmlx/dhtmlxChart/codebase/dhtmlxchart.js" />"></script>
    <link rel="STYLESHEET" type="text/css" href="<c:url value="/dhtmlx/dhtmlxChart/codebase/dhtmlxchart.css"/>"/>
    <script src="<c:url value="/javascript/scripts.js" />"></script>
    <link href="<c:url value="/bootstrap/css/lib/chartist/chartist.min.css"/>" rel="stylesheet">
    <link href="<c:url value="/bootstrap/css/lib/owl.carousel.min.css"/>" rel="stylesheet" />
    <link href="<c:url value="/bootstrap/css/lib/owl.theme.default.min.css"/>" rel="stylesheet" />
    <!-- Bootstrap Core CSS -->
    <link href=" <c:url value="/bootstrap/css/lib/bootstrap/bootstrap.min.css"/>" rel="stylesheet">
    <!-- Custom CSS -->
    <link href="<c:url value="/bootstrap/css/helper.css"/>" rel="stylesheet">
    <link href="<c:url value="/bootstrap/css/style.css"/>" rel="stylesheet">
    <script src="<c:url value="/javascript/scripts.js" />"></script>
    <script src="<c:url value="/javascript/ajax-script.js" />"></script>
    <script type="text/javascript" src="<c:url value="/bootstrap/js/lib/jquery/jquery.min.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/bootstrap/js/lib/bootstrap/js/popper.min.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/bootstrap/js/lib/bootstrap/js/bootstrap.min.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/bootstrap/js/jquery.slimscroll.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/bootstrap/js/sidebarmenu.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/bootstrap/js/lib/sticky-kit-master/dist/sticky-kit.min.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/bootstrap/js/lib/datamap/d3.min.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/bootstrap/js/lib/datamap/topojson.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/bootstrap/js/lib/datamap/datamaps.world.min.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/bootstrap/js/lib/datamap/datamap-init.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/bootstrap/js/lib/weather/jquery.simpleWeather.min.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/bootstrap/js/lib/weather/weather-init.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/bootstrap/js/lib/owl-carousel/owl.carousel-init.js"/>"></script>
    <script type="text/javascript" src="<c:url value="https://cdnjs.com/libraries/Chart.js"/>"></script>
    <script type="text/javascript" src="<c:url value="https://cdnjs.cloudflare.com/ajax/libs/Chart.js/2.9.3/Chart.min.js"/>"></script>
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
        #loadSaccoMemberSavingPerWeekCount {
            width: 100%;
            height: 250px;
        }
        #portfolio {
            background-color: #EFF0F0;
        }

        h5 { color: #000000; }

    </style>
</head>

<body onload="loadCharts();">
<sql:setDataSource dataSource="jdbc/ads"/>
<!-- Main wrapper  -->
<div id="main-wrapper"  >
    <!-- Container fluid  -->
    <div class="container-fluid" id="portfolio" >
        <!-- Start Page Content -->
        <sql:query var="attributeData" >
        SELECT  (
        SELECT Sum(shareValue) AS shareCnt
        FROM sacco_sharepurchase
        WHERE beneficiaryId = ?  AND groupId = ?
        ) AS tot_sharepurchase,
            <sql:param value="${param.memberId}" />
            <sql:param value="${param.groupId}" />
        (
        SELECT Sum(amount) AS loanClearedCnt
        FROM sacco_loan_repayment
        WHERE beneficiaryId = ? AND groupId = ?
        ) AS loansIssued,
            <sql:param value="${param.memberId}" />
            <sql:param value="${param.groupId}" />
        (
        SELECT sum(loansIssued - amount) AS loan_cleared_Cnt
        FROM sacco_loan_repayment
        WHERE beneficiaryId = ? AND groupId = ? And STATUS = 1
        ) AS balancePending,
        <sql:param value="${param.memberId}" />
        <sql:param value="${param.groupId}" />
        (
        SELECT SUM(SHARE) AS shareCnt
        FROM sacco_sharepurchase  ss
        WHERE ss.beneficiaryId = ?  AND ss.groupId = ?
        ) AS tot_sharevalue,
            <sql:param value="${param.memberId}" />
            <sql:param value="${param.groupId}" />
        (
        SELECT SUM(interest) AS loanClearedCnt
        FROM sacco_loan_repayment  slp WHERE slp.beneficiaryId = ? AND slp.groupId = ?
        ) AS interestValue
            <sql:param value="${param.memberId}" />
            <sql:param value="${param.groupId}" />
    </sql:query>
        <c:forEach items="${attributeData.rows}" var="attributeDatas">

        <div class="row">
            <div class="col-md-4">
                <div class="card  p-5">
                    <div class="media widget-ten">
                        <div class="media-left meida media-middle ">
                            <img src="<c:url value="/images/money.png"/>">
                        </div>
                        <div class="media-body media-text-right">
                            <h2 class="color-black">K<c:out value="${attributeDatas.tot_sharepurchase}" /></h2>
                            <p class="m-b-0 color-black"><h4 class="color-black">Amount saved</h4></p>
                        </div>
                    </div>
                </div>
            </div>

            <div class="col-md-4">
                <div class="card  p-5">
                    <div class="media widget-ten">
                        <div class="media-left meida media-middle">
                            <img src="<c:url value="/images/loan.png"/>">
                        </div>
                        <div class="media-body media-text-right">
                            <h2 class="color-black">K<c:out value="${attributeDatas.loansIssued}"/></h2>
                            <p class="m-b-0"><h4 class="color-black">Amount Borrowed</h4></p>
                        </div>
                    </div>
                </div>
            </div>

            <div class="col-md-4">
                <div class="card  p-5">
                    <div class="media widget-ten">
                        <div class="media-left meida media-middle ">
                            <img src="<c:url value="/images/law.png"/>">
                        </div>
                        <div class="media-body media-text-right">
                            <h2 class="color-black">K<c:out value="${attributeDatas.balancePending}" /></h2>
                            <p class="m-b-0 "> <h4 class="color-black">Balance Pending</h4></p>
                        </div>
                    </div>
                </div>
            </div>

            <div class="col-md-6">
                <div class="card  p-5">
                    <div class="media widget-ten">
                        <div class="media-left meida media-middle ">
                            <img src="<c:url value="/images/purchase.png"/>">
                        </div>
                        <div class="media-body media-text-right">
                            <h2 class="color-black"><c:out value="${attributeDatas.tot_sharevalue}" /></h2>
                            <p class="m-b-0 "> <h4 class="color-black">Number of shares</h4></p>
                        </div>
                    </div>
                </div>
            </div>

            <div class="col-md-6">
                <div class="card  p-5">
                    <div class="media widget-ten">
                        <div class="media-left meida media-middle ">
                            <img src="<c:url value="/images/interest.png"/>">
                        </div>
                        <div class="media-body media-text-right">
                            <h2 class="color-black">K<c:out value="${attributeDatas.interestValue}" /></h2>
                            <p class="m-b-0 "> <h4 class="color-black">Total Loan interest</h4></p>
                        </div>
                    </div>
                </div>
            </div>


<%--            <div class="col-md-4">--%>
<%--                <div class="card  p-5">--%>
<%--                    <div class="media widget-ten">--%>
<%--                        <div class="media-left meida media-middle ">--%>
<%--                            <img src="<c:url value="/images/growth.png"/>">--%>
<%--                        </div>--%>
<%--                        <div class="media-body media-text-right">--%>
<%--                            <h2 class="color-black"><c:out value="${attributeDatas.loansCleared}" /></h2>--%>
<%--                            <p class="m-b-0 "> <h4 class="color-black">Profit Amount</h4></p>--%>
<%--                        </div>--%>
<%--                    </div>--%>
<%--                </div>--%>
<%--            </div>--%>


            </c:forEach>
        </div>
        <div class="row">
            <div class="col-lg-5">
                <div class="card">
                    <div class="card-title">
                    </div>
                    <div>
                        <h5><b>Sacco Member Details</b></h5>
                        <hr>
                    <sql:query var="memberData" >

                        SELECT  CONCAT(b.firstName , " ",  b.lastName) fullName, b.NRC, t.townName, sg.groupName, sm.creationTime
                        FROM sacco_members sm
                        JOIN beneficiaries b ON b.beneficiaryId = sm.beneficiaryId
                        JOIN sacco_groups sg ON sg.groupId = sm.groupId
                        JOIN towns t ON b.town = t.townId
                        WHERE sm.groupId = ? AND b.beneficiaryId = ?
                        <sql:param value="${param.groupId}" />
                        <sql:param value="${param.memberId}" />

                    </sql:query>
                    <c:forEach items="${memberData.rows}" var="memberDatas">
                        <h5>Name: <c:out value="${memberDatas.fullName}"/></h5><br>

                        <h5>NRC: <c:out value="${memberDatas.NRC}"/></h5><br>

                        <h5>Member Since: <fmt:formatDate type = "both" value = "${memberDatas.creationTime}" /> </h5><br>

                        <h5>Group: <c:out value="${memberDatas.groupName}"/></h5><br>

                        <h5>Location: <c:out value="${memberDatas.townName}"/></h5>
                    </c:forEach>
                    </div>
                </div>
            </div>
            <!-- /# column -->

            <div class="col-lg-7">
                <div class="card nestable-cart">
                    <div class="card-title">
                        <h5><b>Saving per month</b></h5>
                    </div>
                    <div id="loadSaccoMemberSavingPerWeekCount"></div>

                </div>
            </div>
        </div>




    <script>

        function loadCharts() {
            loadSaccoMemberSavingPerWeekCount();
        }


        function loadSaccoMemberSavingPerWeekCount() {
            let groupId = ${param.groupId};
            let memberId = ${param.memberId};
            let savingDataUrl = "<c:url value="../data/sacco_member_saving_per_meeting_data.jsp"/>?groupId="+groupId+"&memberId="+memberId;
            let loadSaccoMemberSavingPerWeekCount =  new dhtmlXChart({
                view:"line",
                container:"loadSaccoMemberSavingPerWeekCount",
                value:"#volume#",
                label:"#volume#",
                tooltip: "#week#",
                item:{
                    borderColor:"#ffffff",
                    color:"#5CE53D"
                },
                line:{
                    color:"#ff9900",
                    width:5
                },
                xAxis:{
                    title:"Month(s)",
                    template:"#week#"
                },
                yAxis:{
                    title:"Amount (K) per Month(s)"
                },
            });
            loadSaccoMemberSavingPerWeekCount.load(savingDataUrl,"json");
        }
    </script>
</body>
</html>
