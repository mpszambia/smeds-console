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

    <style>
        #loadFarmerGenderPopulationCount {
            width: 100%;
            margin-left: 50px;
            height: 250px;
        }
        #loadRegisteredFarmersPerDistrictChartData{
            width: 100%;
            margin-left: 50px;
            height: 250px;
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
        <div class="row">
            <div class="col-lg-5">
                <div class="card nestable-cart">
                    <div class="card-title">
                        <h4>Registered Farmers Per District</h4>
                    </div>
                    <div id="loadRegisteredFarmersPerDistrictChartData"></div>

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
    </div>
</div>





        <script>

            function loadCharts() {
                loadRegisteredFarmersPerDistrictChartData();
                loadFarmerGenderPopulationCount();
            }

        <%--    function loadRegisteredFarmersPerDistrictChartData(){--%>
        <%--alert("hey am loading");--%>
        <%--        fetch('<c:url value="data/loadRegisteredFarmersPerDistrictChartData.jsp?schemeId=${param.schemeId}"/>')--%>
        <%--            .then(function(response) {--%>
        <%--                return response.json();--%>
        <%--            })--%>
        <%--            .then(function(ids) {--%>
        <%--                new Chart(document.getElementById("loadRegisteredFarmersPerDistrictChartData"), {--%>
        <%--                    type: 'bar',--%>
        <%--                    data: {--%>
        <%--                        labels: ids.map(function(id) {--%>
        <%--                            return id.name;--%>
        <%--                        }),--%>
        <%--                        datasets: [--%>
        <%--                            {--%>
        <%--                                label: "Number of Registered Farmers",--%>
        <%--                                backgroundColor: backgroundColorr,--%>
        <%--                                data: ids.map(function(id) {--%>
        <%--                                    return id.volume;--%>
        <%--                                }),--%>
        <%--                            },--%>

        <%--                        ]--%>
        <%--                    },--%>
        <%--                    options: {--%>
        <%--                        legend: { display: false },--%>


        <%--                    },--%>

        <%--                });--%>

        <%--            });--%>


        <%--        var backgroundColorr = function() {--%>
        <%--            var r = Math.floor(Math.random() * 255);--%>
        <%--            var g = Math.floor(Math.random() * 255);--%>
        <%--            var b = Math.floor(Math.random() * 255);--%>
        <%--            var c = Math.floor(Math.random() * 255);--%>
        <%--            return "rgb(" + r + "," + g + "," + b + "," + c + ")";--%>
        <%--        };--%>


        <%--    }--%>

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

       function loadRegisteredFarmersPerDistrictChartData() {
        am4core.ready(function () {

         // Themes begin
         am4core.useTheme(am4themes_animated);
         // Themes end

         // Create chart instance
         var chart = am4core.create("loadRegisteredFarmersPerDistrictChartData", am4charts.XYChart3D);

         // Add data
         chart.dataSource.url = "<c:url value="data/loadRegisteredFarmersPerDistrictChartData.jsp?schemeId=${param.schemeId}"/>";

             let
         categoryAxis = chart.xAxes.push(new am4charts.CategoryAxis());
         categoryAxis.dataFields.category = "name";
         categoryAxis.renderer.labels.template.rotation = 270;
         categoryAxis.renderer.labels.template.hideOversized = false;
         categoryAxis.renderer.minGridDistance = 20;
         categoryAxis.renderer.labels.template.horizontalCenter = "right";
         categoryAxis.renderer.labels.template.verticalCenter = "middle";
         categoryAxis.tooltip.label.rotation = 270;
         categoryAxis.tooltip.label.horizontalCenter = "right";
         categoryAxis.tooltip.label.verticalCenter = "middle";

         let valueAxis = chart.yAxes.push(new am4charts.ValueAxis());
         valueAxis.title.text = "Population";
         valueAxis.title.fontWeight = "bold";

         // Create series
         var series = chart.series.push(new am4charts.ColumnSeries3D());
         series.dataFields.valueY = "volume";
         series.dataFields.categoryX = "name";
         series.name = "Total Count";
         series.tooltipText = "{categoryX}: [bold]{valueY}[/]";
         series.columns.template.fillOpacity = .8;

         var columnTemplate = series.columns.template;
         columnTemplate.strokeWidth = 2;
         columnTemplate.strokeOpacity = 1;
         columnTemplate.stroke = am4core.color("#FFFFFF");

         columnTemplate.adapter.add("fill", function (fill, target) {
             return chart.colors.getIndex(target.dataItem.index);
         })

         columnTemplate.adapter.add("stroke", function (stroke, target) {
             return chart.colors.getIndex(target.dataItem.index);
         })

         chart.cursor = new am4charts.XYCursor();
         chart.cursor.lineX.strokeOpacity = 0;
         chart.cursor.lineY.strokeOpacity = 0;

     }); // end am4core.ready()

 }

        </script>
</body>
</html>
