<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
<%@ page import="com.ads.agropay.persistence.views.Scheme" %>
<%@ page contentType="text/html" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<html>
<head>

    <%--@TODO - Make this page allow a user to select between crops, using a drop down list or a tab--%>
    <title>No Context</title>
    <script src="<c:url value="/dhtmlx/dhtmlxChart/codebase/dhtmlxchart.js" />"></script>
    <%--<script src="<c:url value="/javascript/scripts.js" />"></script>--%>
    <link rel="STYLESHEET" type="text/css" href="<c:url value="/dhtmlx/dhtmlxChart/codebase/dhtmlxchart.css"/>"/>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <%
        Long schemeId = Long.valueOf(request.getParameter("schemeId"));
        RestResponse<Scheme> restResponse = ConsoleApplicationCore.getInstance().getSchemeResource().getById(schemeId);
        Scheme scheme = new Scheme();
        if(restResponse.isSuccess()){
            scheme = restResponse.getPayload();
        }
        pageContext.setAttribute("scheme", scheme);

    %>

    <style>
        .dhx_chart_title{
            padding-left:3px
        }

        .infotable {
            border-right: 5px #F7F7FF solid;
            border-top: 5px #F7F7FF solid;
            border-bottom: 5px #F7F7FF solid;
            background-color: #F7F7FF;
            table-layout: fixed;
        }

        .infotableborder {
            border-left: 1px #9CBEE7 solid;
            border-right: 1px #9CBEE7 solid;
            border-top: 1px #9CBEE7 solid;
            border-bottom: 1px #9CBEE7 solid;
        }

        .contexticon {
            border-right: 1px #9CBEE7 solid;
        }
    </style>

</head>
<body onload="loadLocationVolumeChart();"
      background="<c:url value="/images/body_white.gif"/>"
      marginwidth="0"
      marginheight="0">
<table class="infotableborder" width="100%" border="0" cellspacing="0" cellpadding="0">
    <tr>
        <td>
            <table class="infotable" width="100%" border="0" cellspacing="0" cellpadding="2">
                <tr>
                    <td valign="top" width="40"><img src="<c:url value="/images/icons/biginfo.gif"/>" width="30"
                                                     height="22"></td>
                    <td width="100%"><b>Shows scheme details.</b></td>
                </tr>
                <tr>
                    <td valign="top" colspan="2">
                        <BR>
                        <ul>
                            <li><b>Scheme Name:</b> ${scheme.schemeName}</li>
                            <li>&nbsp;&nbsp;Scheme Code: ${scheme.schemeCode}</li>
                        </ul>
                    </td>
                </tr>

            </table>
        </td>
    </tr>
</table>
<br>
<%--adjacent--%>
<div id="location_stocks_chart_container" style=" display: block; width:90%;height:45%;background-color:#fff6ac;
border:1px solid #A4BED4;float:left;margin-left: 20px;"></div>
<script type="text/javascript">

    var locationVolumeChart;

    function loadLocationVolumeChart(){
        if(locationVolumeChart){
            locationVolumeChart.destructor();
        }
        locationVolumeChart =  new dhtmlXChart({
            view:"bar",
            width:60,
            container:"location_stocks_chart_container",
            value:"#totalVolume#",
            color:"#64FE2E",
            radius:0,
            label:"#totalVolume#",
            tooltip: "#totalVolume#",

            item:{
                borderColor:"#ffffff",
                color:"#000000"
            },
            line:{
                color:"#ff9900",
                width:3
            },


            xAxis:{
                title: " Location Maize Stock Levels",
                template: "#stockState#",
                lines: true

            },

            yAxis:{
                start:0,
                end:20000,
                step:5000,
                title:"&nbsp;&nbsp;Tonnes",
                lines:true
            }
        });
        locationVolumeChart.load("<c:url value="data/location_stock_levels_data.jsp?schemeId=${scheme.schemeId}&productId=1"/>","xml");
    }
</script>

</body>
</html>
