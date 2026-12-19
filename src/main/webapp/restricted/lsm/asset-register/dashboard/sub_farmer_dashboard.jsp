<%--
  Mobile Payment Solutions.
  Author: Emmanuel
  Date: Feb 17, 2020
  Time: 4:44:35 PM
  Purpose:Asset Dashboard
  To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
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
<sql:setDataSource dataSource="jdbc/ads"/>
<div  style="display: block; width:25%;height:85%;background-color:#ffffff;
border:1px solid #A4BED4;float:left;margin-right:10px;margin-left:10px;margin-bottom: 20px;">

    <table>
        <tr>
            <td>
                <table style="margin-left:10px;margin-top:10px" border="0" cellspacing="0" cellpadding="1"  >
                    <tr>
                        <td>
                            <b> Farmer Details </b>
                            <hr>
                        </td>
                    </tr>
                    <sql:query var="farmerData" >

                        SELECT  DISTINCT(pfa.farmerId),CONCAT(b.firstName,' ',b.lastName) AS NAMES,rsx.recipientEmails AS recipientEmails ,
                        pat.assetTypeName,l.locationName,b.nrc,b.gender,b.active,SUM(pfa.units) AS unitCount, pfa.assetId,
                        pfa.assetReference, pfa.units, pfa.`creationTime`
                        FROM production_assets pfa
                        LEFT JOIN production_assets pa ON pfa.`assetId` = pa.`assetId`
                        LEFT JOIN beneficiaries b ON b.`beneficiaryId` = pfa.`farmerId`
                        LEFT JOIN locations l ON  pfa.locationId = l.locationId
                        LEFT JOIN production_asset_types pat ON  pfa.assetTypeId = pat.assetTypeId
                        LEFT JOIN report_subscriptions_xref rsx ON rsx.subscriberId = pfa.`farmerId`
                        WHERE b.beneficiaryId = ? AND pfa.assetTypeId = ?
                        <sql:param value="${param.farmerId}" />
                        <sql:param value="${param.assetTypeID}" />

                    </sql:query>
                    <c:forEach items="${farmerData.rows}" var="farmerDatas">
                        <tr>
                            <td>
                        <tr>
                            <td>
                                <b> Full Name : </b>
                                <c:out value="${farmerDatas.NAMES}"/>
                            </td>
                        </tr>
                        </td>
                        <td>
                            <tr>
                                <td>
                                    <b> NRC : </b>
                                    <c:out value="${farmerDatas.NRC}"/>
                                </td>
                            </tr>
                        </td>
                        <td>
                            <tr>
                                <td>
                                    <b> Email Address  : </b>
                                    <c:set var="recipientEmails" value="${fn:split(farmerDatas.recipientEmails, '@')}" />
                                    <c:out value="${recipientEmails[0]}"/>
                                </td>
                            </tr>
                        </td>
                        <td>
                            <tr>
                                <td>
                                    <b> Asset Type : </b>
                                    <c:out value="${farmerDatas.assetTypeName}"/>(s)
                                </td>
                            </tr>
                        </td>
                        <td>
                            <tr>
                                <td>
                                    <b> Units : </b>
                                    <c:out value="${farmerDatas.unitCount}"/>
                                </td>
                            </tr>
                        </td>
                        <td>
                            <tr>
                                <td>
                                    <b> Cooperative  : </b>
                                    <c:out value="${farmerDatas.locationName}"/>
                                </td>
                            </tr>
                        </td>

                        </tr>
                    </c:forEach>
                </table>

            </td>
        </tr>

    </table>

</div>
<%--adjacent--%>
<div id="farmer_volume_chart_container" style=" display: block; width:70%;height:85%;background-color:#ffffff;
border:1px solid #A4BED4;float:right;margin-bottom: 20px;"></div>
<script type="text/javascript">

    var dhxModuleLayout, dhxLayoutCenter;
    var dhtmlxWin;
    var  farmerVolumeChart;

    /**
     *
     */
    function loadCharts(){
        loadFarmerDataUrlChart();
    }

    function loadFarmerDataUrlChart(){
        var farmerDataUrl = '<c:url value="../data/farmer_assets_yeild_volume_data.jsp"/>?farmerId=${param.farmerId}&assetTypeID=${param.assetTypeID}';
        var farmerVolumeChart =  new dhtmlXChart({
            view:"line",
            container:"farmer_volume_chart_container",
            value:"#volume#",
            label:"#volume#",
            tooltip: "#week#",
            item:{
                borderColor:"#ffffff",
                color:"#5CE53D"
            },
            line:{
                color:"#ff9900",
                width:3
            },
            xAxis:{
                title:"Weeks",
                template:"#week#"
            },
            yAxis:{
                title:"Liters per week"
            },
        });

        farmerVolumeChart.load(farmerDataUrl,"json");
    }

</script>

</body>
</html>