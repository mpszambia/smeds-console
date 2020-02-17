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
    <meta http-equiv="cache-control" content="no-store" />
    <meta http-equiv="expires" content="Tue, 01 Jan 1980 1:00:00 GMT" />
    <meta http-equiv="pragma" content="no-cache" />
</head>
<script src="<c:url value="/dhtmlx/dhtmlxChart/codebase/dhtmlxchart.js" />"></script>
<link rel="STYLESHEET" type="text/css" href="<c:url value="/dhtmlx/dhtmlxChart/codebase/dhtmlxchart.css"/>"/>
<script src="<c:url value="/javascript/scripts.js" />"></script>
<link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">


<style>
    .dhx_chart_title{
        padding-left:3px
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
         height="24" >
</div>

<%--first row of charts here--%>
<div id="provincial_population_chart_container" style="width:97%;height:45%;background-color:#E9F1E7;
border:1px solid #A4BED4;float:left;margin-right:10px;margin-left:10px;margin-bottom: 20px;"></div>
<%--below--%>
<div id="district_population_chart_container" style="display: block; width:65%;height:45%;background-color:#E9F1E7;
border:1px solid #A4BED4;float:left;margin-right:10px;margin-left:10px;margin-bottom: 20px;"></div>
<%--adjacent--%>
<div id="gender_population_chart_container" style=" display: block; width:32%;height:45%;background-color:#E9F1E7;
border:1px solid #A4BED4;float:right;margin-bottom: 20px;"></div>
<script type="text/javascript">


    var dhxModuleLayout, dhxLayoutCenter;
    var dhtmlxWin;

    var provinceDataUrl = '<c:url value="../data/district_population_count_data.jsp"/>';
    var searchProvince = 5;
    var searchLocation = 1;
    var searchProduct = 1;

    var locationVolumeChart, provincialPopulationChart, districtPopulationChart,genderVolumeChart;


    /**
     *
     */
    function loadCharts(){
        loadProvincialFarmerRegisterCountChart();
    }

    function refreshCharts(){
        loadProvincialFarmerRegisterCountChart();
        loadDistrictFarmerRegisterCountChart();
        loadMaleAndFemaleCountChart();

    }

    function loadProvincialFarmerRegisterCountChart(){
        if(provincialPopulationChart){
            provincialPopulationChart.destructor();
        }
        provincialPopulationChart =  new dhtmlXChart({
            view:"bar",
            width:60,
            container:"provincial_population_chart_container",
            value:"#volume#",
            color:"#87D056",
            radius:0,
            label:"#volume#",
            tooltip: "Click to view further details.",

            item:{
                borderColor:"#ffffff",
                color:"#000000"
            },
            line:{
                color:"#ff9900",
                width:3
            },


            xAxis:{
                title: " Provincial Registered Farmers",
                template: "#province#",
                lines: true

            },

            yAxis:{
                start:0,
                end:10000,
                step:1000,
                title:"&nbsp;&nbsp;Population",
                lines:true
            }


        });

        provincialPopulationChart.attachEvent("onItemClick", loadDistrictFarmerRegisterCountChart);
        provincialPopulationChart.load("<c:url value="../data/province_population_count_data.jsp" />","xml");
    }

    function loadDistrictFarmerRegisterCountChart(compoundIds){
        if(districtPopulationChart){
            districtPopulationChart.destructor();
        }


        //var provinceName = split me using @ as delimiter
        var array = compoundIds.split('@');
        var id = array[0];
        var provinceName = array[1];


        districtPopulationChart =  new dhtmlXChart({
            view:"bar",
            width:60,
            container:"district_population_chart_container",
            value:"#volume#",
            color:"#69C47A",
            radius:0,
            label:"#volume#",
            tooltip: "Click to view further details",

            item:{
                borderColor:"#ffffff",
                color:"#000000"
            },
            line:{
                color:"#ff9900",
                width:3
            },


            xAxis:{
                title: provinceName+" Registered Farmers" ,
                template: "#district#",
                lines: true

            },

            yAxis:{
                start:0,
                end:10000,
                step:1000,
                title:"&nbsp;&nbsp;Population",
                lines:true
            }


        });

        districtPopulationChart.attachEvent("onItemClick",loadMaleAndFemaleCountChart);
        districtPopulationChart.load(provinceDataUrl + "?provinceId=" + id,"xml");
        document.getElementById("district_population_chart_container").style.display = 'block';
    }



    /*New Chart for gender population*/
    function loadMaleAndFemaleCountChart(compoundIds){

        if(genderVolumeChart){
            genderVolumeChart.destructor();
        }
        //var locationName = split me using @ as delimiter
        var array = compoundIds.split('@');
        var districtId = array[0];
        var districtName = array[1];
        var locationDataUrl = '<c:url value="../data/getGenderPopulationcountJsonResponse.jsp"/>?districtId='+districtId;

         genderVolumeChart =  new dhtmlXChart({
            view:"pie",
            container:"gender_population_chart_container",
            value:"#volume#",
            color: "#color#",
            lable:"#gender#",
            legend:{
                width: 65,
                align: "left",
                valign: "top",
                marker:{
                    type: "round",
                    width: 13
                },
                template: "#gender#",
            },

            pieInnerText:"<b>#volume#</b>"
        });

        genderVolumeChart.load(locationDataUrl,"json");
        document.getElementById("gender_population_chart_container").style.display = 'block';


    }




</script>

</body>
</html>