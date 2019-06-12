<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.Input" %>
<%@ page import="java.util.Calendar" %>
<%@ page import="java.util.List" %>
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

<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.css"/>">
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlx.css"/>">
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlxChart/codebase/dhtmlxchart.css"/>"/>
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/layout/codebase/skins/dhtmlxlayout_dhx_skyblue.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/windows/codebase/skins/dhtmlxwindows_dhx_skyblue.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">

<script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcommon.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlx.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcontainer.js"/>"></script>
<script src="<c:url value="/dhtmlx/dhtmlxChart/codebase/dhtmlxchart.js" />"></script>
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
    pageContext.setAttribute("defaultInputId", 1);
    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    pageContext.setAttribute("currentUser", currentUser);
    List<Input> inputs = ConsoleApplicationCore.getInstance().getInputsResource().getAllInputsBySupplier(currentUser.getOrganizationId()).getPayload().getValues();
    pageContext.setAttribute("inputs", inputs);


%>
<style>
    .dhx_chart_title {
        padding-left: 3px
    }

</style>
<sql:setDataSource dataSource="jdbc/ads"/>
<body onload="loadCharts();" style="background-color:${pageColor};">
<div id="toolBarObj"></div>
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
    var currentInputId = 0;
    var currentInputName = "";
    var stateMap;

    var provinceDataUrl = '<c:url value="data/all_input_locations_stock_levels_data.jsp"/>';
    var locationDataUrl = '<c:url value="data/single_location_stock_levels_data.jsp"/>';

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
        loadNationalInputsVolumeChart();
    }

    function refreshCharts() {
        loadNationalInputsVolumeChart();
        loadAllLocationsVolumeChart();
        loadLocationLevelChart();

    }


    function setupToolBar(toolbar) {

        toolbar.setIconsPath("<c:url value="/images/icons/"/>");
        toolbar.setSkin('dhx_skyblue');

        /*
               stateMap = new Array();

        <c:forEach items="${inputs}" var="input">
        stateMap["
        ${input.inputId}"] = "
        ${input.inputName} Stock";

        </c:forEach>
        stateMap[""] = "";
        var opts = new Array(

        <c:forEach items="${inputs}" var="input">
                new Array('
        ${input.inputId}', 'obj', '
        ${input.inputName} Stock'),

        </c:forEach>
                new Array('', 'obj', '')
        );

        toolbar.addButtonSelect('btnSelect', 1, "        - Filter -       ", opts, null, null);
        toolbar.addButton('btnLabel', 2, "( None )", null, null);
        toolbar.setItemToolTip('btnLabel','Select an input to view');
        toolbar.disableItem('btnLabel');
         toolbar.addSeparator("sep", 3);
    */


        toolbar.addButton('btnRefresh', 4, "Refresh", "refresh.png", "refresh.png");
        toolbar.setItemToolTip('btnRefresh', 'Refresh the charts');
        toolbar.addSeparator("sep", 5);

        toolbar.attachEvent("onClick", onButtonClick);
        toolbar.attachEvent("onEnter", handleEnter);
        toolbar.attachEvent("onValueChange", displayInputData);


        return true;
    }

    function displayInputData() {
        alert("Hi");
    }

    /**
     *
     * @param itemId
     */
    function handleEnter(itemId) {
        if (itemId == 'searchText') {
            var searchValue = dhxToolbar.getValue(itemId);
            searchMobileNumbers(searchValue);
        }
    }


    function onButtonClick(buttonId) {

        switch (buttonId) {

            case 'btnRefresh' : {
                refreshCharts();
            }
                break;

            default: {
                currentInputId = buttonId;
                currentInputName = stateMap[buttonId];
                setFilterMode();
                loadCharts();
            }
                break;
        }
    }

    function setFilterMode() {
        dhxToolbar.setItemText('btnLabel', "( " + currentInputName + " )");
    }


    function loadNationalInputsVolumeChart() {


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
                title: " National " + currentInputName + " Levels",
                template: "#input#",
                lines: true

            },

            yAxis: {
                start: 0,
                end: 200000,
                step: 50000,
                title: "&nbsp;&nbsp;Tonnes",
                lines: true
            }
        });

        var dataUrl = "<c:url value="data/all_inputs_stock_levels_data.jsp?organizationId=${currentUser.organizationId}"/>";
        nationalVolumeChart.attachEvent("onItemClick", loadAllLocationsVolumeChart);
        nationalVolumeChart.load(dataUrl, "xml");

    }

    function loadAllLocationsVolumeChart(compoundIds) {
        if (provinceVolumeChart) {
            provinceVolumeChart.destructor();
        }

        if (locationVolumeChart) {
            locationVolumeChart.destructor();
            locationVolumeChart = null;
        }
        //var provinceName = split me using @ as delimiter
        var array = compoundIds.split('@');
        currentInputId = array[0];
        var inputName = array[1];

        if (nationalVolumeChart) {
//            alert('What color is '+inputName+'? Color-code my bar graph to the same color for intuitive user-experience');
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
                title: inputName + " Stock Levels",
                template: "#locationCode#",
                lines: true

            },

            yAxis: {
                start: 0,
                end: 50000,
                step: 10000,
                title: "&nbsp;&nbsp;Tonnes",
                lines: true
            }


        });

        provinceVolumeChart.attachEvent("onItemClick", loadLocationLevelChart);
        provinceVolumeChart.load(provinceDataUrl + "?inputId=" + currentInputId, "xml");
        document.getElementById("province_location_input_sales_chart_container").style.display = 'block';
    }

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
                title: locationName + " " + currentInputName + " Snapshot",
                template: "#stockState#",
                lines: true
            },

            yAxis: {
                start: 0,
                end: 250,
                step: 100,
                title: "&nbsp;&nbsp;Tonnes",
                lines: true
            }

        });

        locationVolumeChart.load(locationDataUrl + "?locationId=" + locationId + "&inputId=" + currentInputId, "xml");
        document.getElementById("location_input_sales_chart_container").style.display = 'block';


    }


    dhxToolbar = new dhtmlXToolbarObject("toolBarObj");
    setupToolBar(dhxToolbar);


</script>

</body>
</html>