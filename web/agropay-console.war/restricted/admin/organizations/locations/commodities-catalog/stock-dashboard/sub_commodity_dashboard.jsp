<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.CommodityCatalog" %>
<%@ page import="java.util.Calendar" %>
<%--
  Mobile Payment Solutions.
  User: marcus
  Date: Nov 28, 2010
  Time: 3:33:35 PM
  Purpose:
  To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<html>
<head>
    <meta http-equiv="cache-control" content="no-store"/>
    <meta http-equiv="expires" content="Tue, 01 Jan 1980 1:00:00 GMT"/>
    <meta http-equiv="pragma" content="no-cache"/>
</head>
<script src="<c:url value="/dhtmlx/dhtmlxChart/codebase/dhtmlxchart.js" />"></script>
<link rel="STYLESHEET" type="text/css" href="<c:url value="/dhtmlx/dhtmlxChart/codebase/dhtmlxchart.css"/>"/>
<script src="<c:url value="/javascript/scripts.js" />"></script>
<link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
<%

    String[] monthName = {"January", "February",
            "March", "April", "May", "June", "July",
            "August", "September", "October", "November",
            "December"};
    Calendar cal = Calendar.getInstance();
    String month = monthName[cal.get(Calendar.MONTH)];
    pageContext.setAttribute("month", month);
    String pageColor = "#e6f5fb";
    pageContext.setAttribute("pageColor", pageColor);
    Long commodityId = Long.valueOf(request.getParameter("commodityId"));
    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    Long traderId = currentUser.getOrganizationId();
    CommodityCatalog commodityCatalog = ConsoleApplicationCore.getInstance().getCommoditiesResource().getCommodityCatalog(traderId, commodityId).getPayload();
    pageContext.setAttribute("commodity", commodityCatalog.getCommodity());


%>
<style>
    .dhx_chart_title {
        padding-left: 3px
    }

</style>

<body onload="loadCharts();" style="background-color:${pageColor};">

<div id="refresh" style="margin-top:0; margin-left:0;">
    <img style="border:1px solid #a4bed4;"
         onclick="refreshCharts();"
         onmousedown="buttonDown(this);changeBackColor(this,true);"
         onmouseup="buttonUp(this);
         changeBackColor(this,false);"
         src="<c:url value="/images/icons/refresh.png"/>"
         alt="refresh the charts"
         width="24"
         height="24">
</div>

<%--first row of charts here--%>
<div id="national_location_stock_level_chart_container" style="width:97%;height:45%;background-color:#fff6ac;
border:1px solid #A4BED4;float:left;margin-right:10px;margin-left:10px;margin-bottom: 20px;"></div>
<%--below--%>
<div id="province_location_stock_level_chart_container" style="display: block; width:70%;height:45%;background-color:#fff6ac;
border:1px solid #A4BED4;float:left;margin-right:10px;margin-left:10px;margin-bottom: 20px;"></div>
<%--adjacent--%>
<div id="location_stock_level_chart_container" style=" display: block; width:27%;height:45%;background-color:#fff6ac;
border:1px solid #A4BED4;float:right;margin-bottom: 20px;"></div>
<script type="text/javascript">


    var dhxModuleLayout, dhxLayoutCenter;
    var dhtmlxWin;

    var provinceDataUrl = '<c:url value="data/province_stock_levels_data.jsp/province_stock_levels_data.jsp"/>';
    var locationDataUrl = '<c:url value="data/location_stock_levels_data.jsp/location_stock_levels_data.jsp"/>';

    var searchProvince = 5;
    var searchLocation = 1;
    var searchProduct = 1;

    var volumeChart, completedPercentageChart, fulfilledChart, overSpillChart, regDisChart, cicoChart, wiwoChart;
    var locationVolumeChart, nationalVolumeChart, yearVolumeChart, provinceVolumeChart;
    var dhxToolbar, dhxFilterToolbar;
    var month = "${month}";

    function changeBackColor(element, state) {
        if (state) {
            element.style.backgroundColor = '#fff2a6';
        } else {
            element.style.backgroundColor = '${pageColor}';

        }
    }

    /**
     *
     */
    function loadCharts() {
        loadNationalVolumeChart();
    }

    function refreshCharts() {
        loadNationalVolumeChart();
        loadProvinceVolumeChart();
        loadLocationLevelChart();

    }

    function loadNationalVolumeChart() {
        if (nationalVolumeChart) {
            nationalVolumeChart.destructor();
        }
        nationalVolumeChart = new dhtmlXChart({
            view: "bar",
            width: 60,
            container: "national_location_stock_level_chart_container",
            value: "#volume#",
            color: "#64FE2E",
            radius: 0,
            label: "#volume#",
            tooltip: "Click to view further details.",

            item: {
                borderColor: "#ffffff",
                color: "#000000"
            },
            line: {
                color: "#ff9900",
                width: 3
            },


            xAxis: {
                title: " National ${commodity.commodityName} Stock Levels",
                template: "#province#",
                lines: true

            },

            yAxis: {
                start: 0,
                end: 100000,
                step: 10000,
                title: "&nbsp;&nbsp;Units",
                lines: true
            }


        });

        nationalVolumeChart.attachEvent("onItemClick", loadProvinceVolumeChart);
        nationalVolumeChart.load("<c:url value="data/national_stock_levels_data.jsp?commodityId=${param.commodityId}" />", "xml");
    }

    function loadProvinceVolumeChart(compoundIds) {
        if (provinceVolumeChart) {
            provinceVolumeChart.destructor();
        }

        if (locationVolumeChart) {
            locationVolumeChart.destructor();
            locationVolumeChart = null;
        }
        //var provinceName = split me using @ as delimiter
        var array = compoundIds.split('@');
        var id = array[0];
        var provinceName = array[1];

        if (nationalVolumeChart) {
//            alert('What color is '+provinceName+'? Color-code my bar graph to the same color for intuitive user-experience');
            //alert(nationalVolumeChart.item[id].color.value);
        }

        provinceVolumeChart = new dhtmlXChart({
            view: "bar",
            width: 60,
            container: "province_location_stock_level_chart_container",
            value: "#volume#",
            color: "#69C47A",
            radius: 0,
            label: "#volume#",
            tooltip: "Click to view further details",

            item: {
                borderColor: "#ffffff",
                color: "#000000"
            },
            line: {
                color: "#ff9900",
                width: 3
            },


            xAxis: {
                title: provinceName + " ${commodity.commodityName} Stock Levels",
                template: "#locationCode#",
                lines: true

            },

            yAxis: {
                start: 0,
                end: 100000,
                step: 10000,
                title: "&nbsp;&nbsp;Tonnes",
                lines: true
            }


        });

        provinceVolumeChart.attachEvent("onItemClick", loadLocationLevelChart);
        provinceVolumeChart.load(provinceDataUrl + "?commodityId=${param.commodityId}&provinceId=" + id, "xml");
        document.getElementById("province_location_commodity_sales_chart_container").style.display = 'block';
    }

    /*New Chart for receipt volume*/
    function loadLocationLevelChart(compoundIds) {
        if (locationVolumeChart) {
            locationVolumeChart.destructor();
        }

        //var locationName = split me using @ as delimiter
        var array = compoundIds.split('@');
        var locationId = array[0];
        var locationName = array[1];

        locationVolumeChart = new dhtmlXChart({
            view: "bar",
            width: 60,
            container: "location_stock_level_chart_container",
            value: "#totalVolume#",
            color: "#336E3D",
            radius: 0,
            label: "#totalVolume#",
            tooltip: "#totalVolume#",
            item: {
                borderColor: "#ffffff",
                color: "#000000"
            },
            line: {
                color: "#ff9900",
                width: 10
            },
            xAxis: {
                title: locationName + " ${commodity.commodityName} Snapshot ",
                template: "#stockState#",
                lines: true
            },

            yAxis: {
                start: 0,
                end: 100000,
                step: 10000,
                title: "&nbsp;&nbsp;Tonnes",
                lines: true
            }

        });

        locationVolumeChart.load(locationDataUrl + "?commodityId=${param.commodityId}&locationId=" + locationId, "xml");
        document.getElementById("location_commodity_sales_chart_container").style.display = 'block';


    }

</script>

</body>
</html>