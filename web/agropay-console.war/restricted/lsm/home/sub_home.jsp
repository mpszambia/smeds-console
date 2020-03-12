<%@ page contentType="text/html" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix = "fmt" uri = "http://java.sun.com/jsp/jstl/fmt" %>
<c:import var="myData" url="../dashboard/sub_dashboard.milk_collection_perweek.jsp"/>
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
<!-- Main wrapper  -->
<div id="main-wrapper"  >
    <!-- Container fluid  -->
    <div class="container-fluid" id="portfolio" >
        <!-- Start Page Content -->
        <sql:query var="attributeData" >
            SELECT  (
            SELECT COUNT(DISTINCT pa.farmerId)
            FROM   production_assets pa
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
        </sql:query>
        <c:forEach items="${attributeData.rows}" var="attributeDatas">

            <div class="card">
                <div class="dropdown">
                    <button class="btn btn-secondary dropdown-toggle" type="button" id="dropdownMenuButton" data-toggle="dropdown" aria-haspopup="true" aria-expanded="false">
                        Select LiveStock
                    </button>
                    <div class="dropdown-menu" aria-labelledby="dropdownMenuButton">
                        <a class="dropdown-item" href="">Dairy Cows</a>
                        <a class="dropdown-item" href="">Dairy Goats</a>
                    </div>
                </div>
            </div>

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
                            <img src="<c:url value="/images/cow.png"/>">
                        </div>
                        <div class="media-body media-text-right">
                            <h2 class="color-black"><c:out value="${attributeDatas.tot_unity}" /></h2>
                            <p class="m-b-0 "> <h4 class="color-black">Total animals</h4></p>
                        </div>
                    </div>
                </div>
            </div>
            <div class="col-md-3">
                <div class="card  p-20">
                    <div class="media widget-ten">
                        <div class="media-left meida media-middle">
                            <img src="<c:url value="/images/milk.png"/>">
                        </div>
                        <div class="media-body media-text-right">
                            <h2 class="color-black"><c:out value="${attributeDatas.tot_literWeekly}"/>(L)</h2>
                            <p class="m-b-0"><h4 class="color-black">Liters Weekly</h4></p>
                        </div>
                    </div>
                </div>
            </div>
            <div class="col-md-3">
                <div class="card  p-20">
                    <div class="media widget-ten">
                        <div class="media-left meida media-middle">
                            <img src="<c:url value="/images/milk.png"/>">
                        </div>
                        <div class="media-body media-text-right">
                            <h2 class="color-black"><c:out value="${attributeDatas.tot_literMonthly}" />(L)</h2>
                            <p class="m-b-0"><h4 class="color-black">Liters This Month</h4></p>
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
                        <h4>Milk collection per week</h4>
                    </div>
                    <div>
                        <canvas id="loadLitersPerDayChart" width="400" height="100"></canvas>
                    </div>
                </div>
            </div>
            <!-- /# column -->

            <div class="col-lg-5">
                <div class="card nestable-cart">
                    <div class="card-title">
                        <h4>Dairy cow Breeds</h4>
                    </div>
                    <div id="breadChart"></div>

                </div>
            </div>
        </div>

        <div class="row">
            <div class="col-lg-7">
                <div class="card ">
                    <div class="card-title">
                        <h4>Number of Dairy cows Per Farmer</h4>
                    </div>
                    <div>
                        <canvas id="loadLitersPerDistrictChart" width="400" height="100"></canvas>
                    </div>
                </div>
            </div>

            <div class="col-lg-5">
                <div class="card">
                    <div class="card-title">
                        <h4>Dairy coorperatives</h4>
                    </div>
                    <div id="milkCollectionPerMcc">
                        <!-- column -->
                                <div class="card-body makeDivScroll">
                                        <sql:query var="coorperativeData" >
                                            SELECT l.locationId, l.locationName, o.organizationName, l.locationType, t.townName,l.active
                                            FROM scheme_locations sl, locations l, towns t, organizations o
                                            WHERE sl.schemeId =  ?
                                            AND sl.locationId = l.locationId
                                            AND l.townId = t.townId
                                            AND o.organizationId = l.parentOrganizationId
                                            <sql:param value="4" />
                                        </sql:query>

                                            <div class="card-body">
                                                <div class="table-responsive">
                                                    <table class="table table-hover ">
                                                        <thead>
                                                        <tr>
                                                            <th>District</th>
                                                            <th>Location Name</th>
                                                            <th>Active</th>
                                                        </tr>
                                                        </thead>
                                                        <c:forEach items="${coorperativeData.rows}" var="coorperativeDatas">

                                                            <tbody>
                                                            <tr>
                                                                <td><c:out value="${coorperativeDatas.townName}"/></td>
                                                                <td><c:out value="${coorperativeDatas.locationName}"/></td>
                                                                <c:if test="${coorperativeDatas.active == true}">
                                                                <td>Yes</td>
                                                                </c:if>
                                                                <c:if test="${coorperativeDatas.active == false}">
                                                                    <td>No</td>
                                                                </c:if>
                                                            </tr>
                                                            </tbody>
                                                        </c:forEach>
                                                    </table>
                                                </div>
                                </div>
                        <!-- column -->
                    </div>
                </div>
            </div>
            <!-- /# column -->
        </div>

        </div>

        <div class="row">
            <div class="col-lg-12">
                <div class="card nestable-cart">
                    <div class="card-title">
                        <h4>Milk collection Comparision per MCC</h4>
                    </div>
                            <!-- HTML -->
                            <div id="chartdiv"></div>
                    </div>
                </div>
            </div>
</div>


    <script>

            function loadCharts() {
                loadLitersPerDistrictChart();
                loadLitersPerDayChart();
                loadBreedChart();
                loadComparisionByMcc();

            }


            function loadLitersPerDistrictChart(){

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

                fetch('<c:url value="../dashboard/sub_dashboard_province_chart.jsp"/>')
                    .then(function(response) {
                        return response.json();
                    })
                    .then(function(ids) {
                        new Chart(document.getElementById("loadLitersPerDistrictChart"), {
                            type: 'bar',
                            data: {
                                labels: ids.map(function(id) {
                                    return id.name;
                                }),
                                datasets: [
                                    {
                                        label: "Number of Cows",
                                        backgroundColor: backgroundColorr,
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





            function loadLitersPerDayChart(){



                fetch('<c:url value="../dashboard/sub_dashboard.milk_collection_perweek.jsp"/>')
                    .then(function(response) {
                        return response.json();
                    })
                    .then(function(ids) {
                        new Chart(document.getElementById("loadLitersPerDayChart"), {
                            type: 'line',
                            data: {
                                labels: ids.map(function(id) {
                                    return id.week;
                                }),
                                datasets: [
                                    {
                                        label: "Number of Liters",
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





              am4core.ready(function () {
                  // Themes begin
                  am4core.useTheme(am4themes_animated);
                  // Themes end
                  //this is random we dont have enongh data to assemble the script so levaing here for futre use
                  var data = [{
                      "name": "Dummy",
                      "disabled": true,
                      "volume": 1000,
                      "color": am4core.color("#dadada"),
                      "opacity": 0.3,
                      "strokeDasharray": "4,4"
                  }, {
                      "name": "Mapepe MCC",
                      "volume": 501.9
                  }, {
                      "name": "Chisamba MCC",
                      "volume": 301.9
                  }, {
                      "name": "Liteta MCC",
                      "volume": 201.1
                  }, {
                      "name": "Palabana MCC",
                      "volume": 165.8
                  }, {
                      "name": "Fisenge MCC",
                      "volume": 139.9
                  }, {
                      "name": "Magoye MCC",
                      "volume": 139.9
                  }, {
                      "name": "Chibombo MCC",
                      "volume": 128.3
                  }];


                  // cointainer to hold both charts
                  var container = am4core.create("chartdiv", am4core.Container);
                  container.width = am4core.percent(100);
                  container.height = am4core.percent(100);
                  container.layout = "horizontal";

                  container.events.on("maxsizechanged", function () {
                      chart1.zIndex = 0;
                      separatorLine.zIndex = 1;
                      dragText.zIndex = 2;
                      chart2.zIndex = 3;
                  })

                  var chart1 = container.createChild(am4charts.PieChart);
                  chart1.fontSize = 11;
                  chart1.hiddenState.properties.opacity = 0; // this makes initial fade in effect
                  chart1.data = data;
                  chart1.radius = am4core.percent(70);
                  chart1.innerRadius = am4core.percent(40);
                  chart1.zIndex = 1;

                  var series1 = chart1.series.push(new am4charts.PieSeries());
                  series1.dataFields.value = "volume";
                  series1.dataFields.category = "name";
                  series1.colors.step = 2;
                  series1.alignLabels = false;
                  series1.labels.template.bent = true;
                  series1.labels.template.radius = 3;
                  series1.labels.template.padding(0, 0, 0, 0);

                  var sliceTemplate1 = series1.slices.template;
                  sliceTemplate1.cornerRadius = 5;
                  sliceTemplate1.draggable = true;
                  sliceTemplate1.inert = true;
                  sliceTemplate1.propertyFields.fill = "color";
                  sliceTemplate1.propertyFields.fillOpacity = "opacity";
                  sliceTemplate1.propertyFields.stroke = "color";
                  sliceTemplate1.propertyFields.strokeDasharray = "strokeDasharray";
                  sliceTemplate1.strokeWidth = 1;
                  sliceTemplate1.strokeOpacity = 1;

                  var zIndex = 5;

                  sliceTemplate1.events.on("down", function (event) {
                      event.target.toFront();
                      // also put chart to front
                      var series = event.target.dataItem.component;
                      series.chart.zIndex = zIndex++;
                  })

                  series1.ticks.template.disabled = true;

                  sliceTemplate1.states.getKey("active").properties.shiftRadius = 0;

                  sliceTemplate1.events.on("dragstop", function (event) {
                      handleDragStop(event);
                  })

                  // separator line and text
                  var separatorLine = container.createChild(am4core.Line);
                  separatorLine.x1 = 0;
                  separatorLine.y2 = 300;
                  separatorLine.strokeWidth = 3;
                  separatorLine.stroke = am4core.color("#dadada");
                  separatorLine.valign = "middle";
                  separatorLine.strokeDasharray = "5,5";


                  var dragText = container.createChild(am4core.Label);
                  dragText.text = "Drag slices over the line";
                  dragText.rotation = 90;
                  dragText.valign = "middle";
                  dragText.align = "center";
                  dragText.paddingBottom = 5;

                  // second chart
                  var chart2 = container.createChild(am4charts.PieChart);
                  chart2.hiddenState.properties.opacity = 0; // this makes initial fade in effect
                  chart2.fontSize = 11;
                  chart2.radius = am4core.percent(70);
                  chart2.data = data;
                  chart2.innerRadius = am4core.percent(40);
                  chart2.zIndex = 1;

                  var series2 = chart2.series.push(new am4charts.PieSeries());
                  series2.dataFields.value = "volume";
                  series2.dataFields.category = "name";
                  series2.colors.step = 2;

                  series2.alignLabels = false;
                  series2.labels.template.bent = true;
                  series2.labels.template.radius = 3;
                  series2.labels.template.padding(0, 0, 0, 0);
                  series2.labels.template.propertyFields.disabled = "disabled";

                  var sliceTemplate2 = series2.slices.template;
                  sliceTemplate2.copyFrom(sliceTemplate1);

                  series2.ticks.template.disabled = true;

                  function handleDragStop(event) {
                      var targetSlice = event.target;
                      var dataItem1;
                      var dataItem2;
                      var slice1;
                      var slice2;

                      if (series1.slices.indexOf(targetSlice) != -1) {
                          slice1 = targetSlice;
                          slice2 = series2.dataItems.getIndex(targetSlice.dataItem.index).slice;
                      } else if (series2.slices.indexOf(targetSlice) != -1) {
                          slice1 = series1.dataItems.getIndex(targetSlice.dataItem.index).slice;
                          slice2 = targetSlice;
                      }


                      dataItem1 = slice1.dataItem;
                      dataItem2 = slice2.dataItem;

                      var series1Center = am4core.utils.spritePointToSvg({x: 0, y: 0}, series1.slicesContainer);
                      var series2Center = am4core.utils.spritePointToSvg({x: 0, y: 0}, series2.slicesContainer);

                      var series1CenterConverted = am4core.utils.svgPointToSprite(series1Center, series2.slicesContainer);
                      var series2CenterConverted = am4core.utils.svgPointToSprite(series2Center, series1.slicesContainer);

                      // tooltipY and tooltipY are in the middle of the slice, so we use them to avoid extra calculations
                      var targetSlicePoint = am4core.utils.spritePointToSvg({
                          x: targetSlice.tooltipX,
                          y: targetSlice.tooltipY
                      }, targetSlice);

                      if (targetSlice == slice1) {
                          if (targetSlicePoint.x > container.pixelWidth / 2) {
                              var value = dataItem1.value;

                              dataItem1.hide();

                              var animation = slice1.animate([{property: "x", to: series2CenterConverted.x}, {
                                  property: "y",
                                  to: series2CenterConverted.y
                              }], 400);
                              animation.events.on("animationprogress", function (event) {
                                  slice1.hideTooltip();
                              })

                              slice2.x = 0;
                              slice2.y = 0;

                              dataItem2.show();
                          } else {
                              slice1.animate([{property: "x", to: 0}, {property: "y", to: 0}], 400);
                          }
                      }
                      if (targetSlice == slice2) {
                          if (targetSlicePoint.x < container.pixelWidth / 2) {

                              var value = dataItem2.value;

                              dataItem2.hide();

                              var animation = slice2.animate([{property: "x", to: series1CenterConverted.x}, {
                                  property: "y",
                                  to: series1CenterConverted.y
                              }], 400);
                              animation.events.on("animationprogress", function (event) {
                                  slice2.hideTooltip();
                              })

                              slice1.x = 0;
                              slice1.y = 0;
                              dataItem1.show();
                          } else {
                              slice2.animate([{property: "x", to: 0}, {property: "y", to: 0}], 400);
                          }
                      }

                      toggleDummySlice(series1);
                      toggleDummySlice(series2);

                      series1.hideTooltip();
                      series2.hideTooltip();
                  }

                  function toggleDummySlice(series) {
                      var show = true;
                      for (var i = 1; i < series.dataItems.length; i++) {
                          var dataItem = series.dataItems.getIndex(i);
                          if (dataItem.slice.visible && !dataItem.slice.isHiding) {
                              show = false;
                          }
                      }

                      var dummySlice = series.dataItems.getIndex(0);
                      if (show) {
                          dummySlice.show();
                      } else {
                          dummySlice.hide();
                      }
                  }

                  series2.events.on("datavalidated", function () {

                      var dummyDataItem = series2.dataItems.getIndex(0);
                      dummyDataItem.show(0);
                      dummyDataItem.slice.draggable = false;
                      dummyDataItem.slice.tooltipText = undefined;

                      for (var i = 1; i < series2.dataItems.length; i++) {
                          series2.dataItems.getIndex(i).hide(0);
                      }
                  })

                  series1.events.on("datavalidated", function () {
                      var dummyDataItem = series1.dataItems.getIndex(0);
                      dummyDataItem.hide(0);
                      dummyDataItem.slice.draggable = false;
                      dummyDataItem.slice.tooltipText = undefined;
                  })

              }); // end am4core.ready()



            function loadBreedChart() {

            am4core.ready(function () {
            // Themes begin
            am4core.useTheme(am4themes_spiritedaway);
            am4core.useTheme(am4themes_animated);
            // Themes end
            // Create chart instance
            var chart = am4core.create("breadChart", am4charts.PieChart);

            chart.dataSource.url = "<c:url value="../dashboard/sub_dashboard_breed_chart.jsp"/>";

            // Add and configure Series
            var pieSeries = chart.series.push(new am4charts.PieSeries());
            pieSeries.dataFields.value = "volume";
            pieSeries.dataFields.category = "breed";
            pieSeries.slices.template.stroke = am4core.color("#fff");
            pieSeries.slices.template.strokeWidth = 2;
            pieSeries.slices.template.strokeOpacity = 1;

            // This creates initial animation
            pieSeries.hiddenState.properties.opacity = 1;
            pieSeries.hiddenState.properties.endAngle = -90;
            pieSeries.hiddenState.properties.startAngle = -90;

        }); // end am4core.ready()
}
</script>
</body>
</html>
