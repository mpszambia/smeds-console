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
        #loadFarmerGenderPopulationCount {
            width: 100%;
            margin-left: 50px;
            height: 250px;
        }
        #loadExpenditurePerWeekCount {
            width: 100%;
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
<!-- Main wrapper  -->
<div id="main-wrapper"  >
    <!-- Container fluid  -->
    <div class="container-fluid" id="portfolio" >
        <!-- Start Page Content -->
        <sql:query var="attributeData" >
            SELECT  (
            SELECT COUNT(*) AS farmerCnt FROM scheme_farmers sf WHERE sf.schemeId = ?
            ) AS tot_farmers,
            (
            SELECT COUNT(pa.assetId)
            FROM   production_assets pa WHERE assetTypeId = 1
            ) AS tot_unity,
            (
            SELECT IFNULL(SUM(pay.units), 0)
            FROM   production_asset_yields pay WHERE yieldDate>= NOW() - INTERVAL 7 DAY
            ) AS tot_literWeekly,
            (
            SELECT IFNULL(SUM(pay.units), 0)
            FROM   production_asset_yields pay WHERE yieldDate = MONTH(CURRENT_DATE()) AND YEAR(pay.yieldDate) = YEAR(CURRENT_DATE())
            ) AS tot_literMonthly
            <sql:param value="${param.schemeId}" />
        </sql:query>
        <c:forEach items="${attributeData.rows}" var="attributeDatas">

        <div class="row">
            <div class="col-md-3">
                <div class="card  p-20">
                    <div class="media widget-ten">
                        <div class="media-left meida media-middle ">
                            <img src="<c:url value="/images/farmer.png"/>">
                        </div>
                        <div class="media-body media-text-right">
                            <h2 class="color-black"><c:out value="${attributeDatas.tot_farmers}" /></h2>
                            <p class="m-b-0 color-black"><h4 class="color-black">Total Farmers</h4></p>
                        </div>
                    </div>
                </div>
            </div>
            <div class="col-md-3">
                <div class="card  p-20">
                    <div class="media widget-ten">
                        <div class="media-left meida media-middle ">
                            <img src="<c:url value="/images/commodity.png"/>">
                        </div>
                        <div class="media-body media-text-right">
                            <h2 class="color-black"><c:out value="${attributeDatas.tot_unity}" /></h2>
                            <p class="m-b-0 "> <h4 class="color-black">Commodity</h4></p>
                        </div>
                    </div>
                </div>
            </div>
            <div class="col-md-3">
                <div class="card  p-20">
                    <div class="media widget-ten">
                        <div class="media-left meida media-middle">
                            <img src="<c:url value="/images/cylinder.png"/>">
                        </div>
                        <div class="media-body media-text-right">
                            <h2 class="color-black"><c:out value="${attributeDatas.tot_literMonthly}"/></h2>
                            <p class="m-b-0"><h4 class="color-black">Volume</h4></p>
                        </div>
                    </div>
                </div>
            </div>
            <div class="col-md-3">
                <div class="card  p-20">
                    <div class="media widget-ten">
                        <div class="media-left meida media-middle">
                            <img src="<c:url value="/images/value.png"/>">
                        </div>
                        <div class="media-body media-text-right">
                            <h2 class="color-black">K<c:out value="${attributeDatas.tot_literWeekly}" /></h2>
                            <p class="m-b-0"><h4 class="color-black">Value</h4></p>
                        </div>
                    </div>
                </div>
            </div>
            </c:forEach>
        </div>
        <div class="row">
            <div class="col-lg-7">

                <div class="card">
                    <div class="card-title">
                        <h4>Farmer registration per week</h4>
                    </div>
                    <div>
                        <canvas id="loadFarmerRegistrationPerWeekChart" width="400" height="100"></canvas>
                    </div>
                </div>
            </div>
            <!-- /# column -->

            <div class="col-lg-5">
                <div class="card nestable-cart">
                    <div class="card-title">
                        <h4>Expenditure per Week</h4>
                    </div>
                    <div id="loadExpenditurePerWeekCount"></div>

                </div>
            </div>
        </div>

        <div class="row">
            <div class="col-lg-7">
                <div class="card ">
                    <div class="card-title">
                        <h4>Number of Farmers Per District</h4>
                    </div>
                    <div>
                        <canvas id="loadFarmerRegistrationPerDistrictChartData" width="400" height="100"></canvas>
                    </div>
                </div>
            </div>

            <div class="col-lg-5">
                <div class="card nestable-cart">
                    <div class="card-title">
                        <h4>Farmer Gender Population Count</h4>
                    </div>
                    <div id="loadFarmerGenderPopulationCount"></div>

                </div>
            </div>

        </div>

        <div class="row">
            <div class="col-lg-12">
                <div class="card nestable-cart">
                    <div class="card-title">
                        <h4>Commodity collection Comparision per District</h4>
                    </div>
                    <!-- HTML -->
                    <div id="chartdiv"></div>
                </div>
            </div>
        </div>
    </div>


    <script>

        function loadCharts() {
            loadFarmerRegistrationPerWeekChart();
            loadFarmerGenderPopulationCount();
            loadExpenditurePerWeekCount();
            loadFarmerRegistrationPerDistrictChartData();
            loadDistrictComparisson();
        }


        function loadFarmerRegistrationPerWeekChart(){

            fetch('<c:url value="data/loadFarmerRegistrationPerWeekChartData.jsp?schemeId=${param.schemeId}"/>')
                .then(function(response) {
                    return response.json();
                })
                .then(function(ids) {
                    new Chart(document.getElementById("loadFarmerRegistrationPerWeekChart"), {
                        type: 'line',
                        data: {
                            labels: ids.map(function(id) {
                                return id.week;
                            }),
                            datasets: [
                                {
                                    label: "Number of Registered Farmers",
                                    backgroundColor: 'rgba(0, 119, 204, 0.3)',
                                    data: ids.map(function(id) {
                                        return id.volume;
                                    }),
                                },

                            ]
                        },
                        options: {
                            legend: { display: false },
                        }
                    });

                });




        }




        function loadExpenditurePerWeekCount() {
                var expenditureDataUrl = '<c:url value="data/loadFarmerRegistrationExpenditurePerWeekChartData.jsp"/>?schemeId='+${param.schemeId};
                var loadExpenditurePerWeekCount =  new dhtmlXChart({
                    view:"bar",
                    container:"loadExpenditurePerWeekCount",
                    value:"#volume#",
                    label:"#volume#",
                    tooltip: "#week#",
                    item:{
                        borderColor:"#ffffff",
                        color:"#5CE53D"
                    },
                    line:{
                        color:"#ff9900",
                        width:10
                    },
                    xAxis:{
                        title:"Weeks",
                        template:"#week#"
                    },
                    yAxis:{
                        title:"Amount (K) per week"
                    },
                });
            loadExpenditurePerWeekCount.load(expenditureDataUrl,"json");
        }



        function loadFarmerGenderPopulationCount() {
            am4core.ready(function () {
                // Themes begin
                am4core.useTheme(am4themes_spiritedaway);
                am4core.useTheme(am4themes_animated);
                // Themes end
                // Create chart instance
                var chart = am4core.create("loadFarmerGenderPopulationCount", am4charts.PieChart);

                chart.dataSource.url = "<c:url value="data/loadFarmerGenderPopulationChartData.jsp?schemeId=${param.schemeId}"/>";

                // Add and configure Series
                var pieSeries = chart.series.push(new am4charts.PieSeries());
                pieSeries.dataFields.value = "volume";
                pieSeries.dataFields.category = "gender";
                pieSeries.slices.template.stroke = am4core.color("#fff");
                pieSeries.slices.template.strokeWidth = 2;
                pieSeries.slices.template.strokeOpacity = 1;

                // This creates initial animation
                pieSeries.hiddenState.properties.opacity = 1;
                pieSeries.hiddenState.properties.endAngle = -90;
                pieSeries.hiddenState.properties.startAngle = -90;


            }); // end am4core.ready()
        }





        function loadFarmerRegistrationPerDistrictChartData(){

            var backgroundColorr = function() {
                var r = Math.floor(Math.random() * 255);
                var g = Math.floor(Math.random() * 255);
                var b = Math.floor(Math.random() * 255);
                var c = Math.floor(Math.random() * 255);
                return "rgb(" + r + "," + g + "," + b + "," + c + ")";
            };


            // var borderColor = function() {
            //     var r = Math.floor(Math.random() * 255);
            //     var g = Math.floor(Math.random() * 255);
            //     var b = Math.floor(Math.random() * 255);
            //     var c = Math.floor(Math.random() * 255);
            //     return "rgb(" + r + "," + g + "," + b + "," + c + ")";
            // };

            fetch('<c:url value="data/loadFarmerRegistrationPerDistrictChartData.jsp?schemeId=${param.schemeId}"/>')
                .then(function(response) {
                    return response.json();
                })
                .then(function(ids) {
                    new Chart(document.getElementById("loadFarmerRegistrationPerDistrictChartData"), {
                        type: 'bar',
                        data: {
                            labels: ids.map(function(id) {
                                return id.name;
                            }),
                            datasets: [
                                {
                                    label: "Number of Registered Farmers",
                                    backgroundColor: backgroundColorr,
                                    data: ids.map(function(id) {
                                        return id.volume;
                                    }),
                                },

                            ]
                        },
                        options: {
                            legend: { display: false },


                        },

                    });

                });



        }



        function loadDistrictComparisson(){

            am4core.ready(function() {

             // Themes begin
                am4core.useTheme(am4themes_animated);
              // Themes end

                var chart = am4core.create("chartdiv", am4charts.PieChart);
                chart.hiddenState.properties.opacity = 0; // this creates initial fade-in

                chart.dataSource.url = "<c:url value="data/loadFarmerRegistrationPerDistrictComparisonChartData.jsp?schemeId=${param.schemeId}"/>";

                chart.radius = am4core.percent(70);
                chart.innerRadius = am4core.percent(40);
                chart.startAngle = 180;
                chart.endAngle = 360;

                var series = chart.series.push(new am4charts.PieSeries());
                series.dataFields.value = "volume";
                series.dataFields.category = "name";

                series.slices.template.cornerRadius = 10;
                series.slices.template.innerCornerRadius = 7;
                series.slices.template.draggable = true;
                series.slices.template.inert = true;
                series.alignLabels = false;

                series.hiddenState.properties.startAngle = 90;
                series.hiddenState.properties.endAngle = 90;

                chart.legend = new am4charts.Legend();

            }); // end am4core.ready()


        }


    </script>
</body>
</html>
