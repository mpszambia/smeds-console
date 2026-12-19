<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.LocationResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.Location" %>
<%@ page import="com.ads.agropay.persistence.views.AgroDealer" %>
<%@ page import="com.ads.agropay.persistence.views.Town" %>
<%@ page import="com.ads.agropay.persistence.views.enums.LocationType" %>
<%@ page import="java.util.List" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>

<%
    String longitude = "0";
    String latitude = "0";
    AgroDealer agroDealer = (AgroDealer) session.getAttribute(AgroDealer.class.getName());
    LocationResource locationResource = ConsoleApplicationCore.getInstance().getLocationResource();
    Location headOffice = null;
    List<Location> locationList = locationResource.getOrganizationLocations(agroDealer.getOrganizationId()).getPayload().getValues();
    for (Location location : locationList) {
        if (com.ads.agropay.persistence.views.enums.LocationType.resolve(location.getLocationType()) == LocationType.HEAD_OFFICE) {
            headOffice = location;
            break;
        }
    }
    List<Town> towns = ConsoleApplicationCore.getInstance().getTownResource().getAllTowns().getPayload().getValues();
    if(headOffice!=null) {
        longitude = headOffice.getLongitude();
        latitude = headOffice.getLatitude();
    }
    pageContext.setAttribute("agroDealer", agroDealer);
    pageContext.setAttribute("headOffice", headOffice);
    pageContext.setAttribute("widgetWidth", 100);
    pageContext.setAttribute("towns", towns);
    pageContext.setAttribute("longitude", longitude);
    pageContext.setAttribute("latitude", latitude);

%>

<head>
    <title>No Context</title>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <style>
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
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlx.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/windows/codebase/skins/dhtmlxwindows_dhx_skyblue.css"/>">

    <script src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
    <script src="<c:url value="/dhtmlx/dhtmlx.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.js"/>"></script>
    <script src="<c:url value="/dhtmlx/codebase/dhtmlxcontainer.js"/>"></script>
    <script src="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.js"/>"></script>
    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/scripts.js"/>"></script>
    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/dhtml-form-scripts.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/datagrid/codebase/skins/dhtmlxgrid_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn_bricks.css"/>">

    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">

    <script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgridcell.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/excells/dhtmlxgrid_excell_combo.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/excells/dhtmlxgrid_excell_grid.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_start.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcontainer.js"/>"></script>
    <script src="http://maps.googleapis.com/maps/api/js?key=AIzaSyBtRZYLOsn5Z9CYixjt9j2NgPyeqkUL8zA"></script>

    <script type="text/javascript">

        var dhxTabbar,applicationLayout, dhtmlxWin, dhxWins,dhxSatelliteDataGridView,dhxBranchesDataGridView, dhxLayout;
        var satelliteRecordsPerPage = 200;
        var satellitePagesToDisplay = 10;

        var branchRecordsPerPage = 200;
        var branchPagesToDisplay = 10;
        var myToolbar;

        var agroDealerLocation = new google.maps.LatLng(${latitude},${longitude});

        function doOnLoad() {
            setupToolBar();
            initializeDealerMap(${param.agroDealerId});

        }

        function initializeDealerMap(dealerId){
            var mapProp = {
                center:agroDealerLocation,
                zoom:7,
                mapTypeId:google.maps.MapTypeId.ROADMAP
            };
            var dealerLocationMap = new google.maps.Map(document.getElementById("dealerLocationMap"),mapProp);
            var dealerMarker = new google.maps.Marker({
                position:agroDealerLocation,
                animation:google.maps.Animation.DROP
            });
            dealerMarker.setMap(dealerLocationMap);
            var dealerName = new google.maps.InfoWindow({
                content:"${agroDealer.organizationName}"
            });
            dealerName.open(dealerLocationMap,dealerMarker);

        }


        function refreshParentGrid() {
            displayLocationFSPGrid(${param.locationId})
        }

        function setupToolBar() {

            myToolbar = new dhtmlXToolbarObject({
                parent: "toolbarObj"
            });

            myToolbar.setIconsPath("<c:url value="/images/icons/" />");
            myToolbar.setSkin('dhx_skyblue');
            myToolbar.addButton("btnDelete", 0, "&nbsp;Delete", "delete.gif", "delete.gif");
            myToolbar.setItemToolTip('btnDelete', 'Delete this SME retailer');
            myToolbar.addSeparator("sep1", 1);
            myToolbar.attachEvent("onClick", onButtonClick);

            return true;
        }

        function onButtonClick(buttonId) {

            switch (buttonId) {
                case 'btnDelete' : {
                    deleteAgroDealer();
                }
                    break;
            }
        }

        function deleteAgroDealer(){
            alert("Attempt deletion of SME retailer #"+${agroDealer.organizationId});
        }


        function createNewLocation(agroDealerId){
            if(agroDealerId>0){
                //save this field
                var submitUrl = "<c:url value="../actions/actionCreateRetailOutlet.jsp"/>?agroDealerId=${param.agroDealerId}";
                var ajaxRequest = GetBrowserXMLHttpRequest();
                // Create a function that will receive data sent from the server
                ajaxRequest.onreadystatechange = function () {
                    if (ajaxRequest.readyState === 4) {
                        moduleProgressOff();
                        var response = ajaxRequest.responseText;
                        response = response.trim();
                        var resultList = response.split('|');
                        if (resultList.length > 1) {
                            var code = resultList[0];
                            var newValue = resultList[1];
                            if (code === '0') {
                                //update successful, refresh satellite grid
                                reloadMe(agroDealerId);
                            }else{
                                //not successful with update, notify user
                            }
                        }

                    }
                };
                ajaxRequest.open("GET", submitUrl, true);
                ajaxRequest.send(null);
                moduleProgressOn();

            }else{
                alert("Enter a value for this field.");
            }
        }

        function reloadMe(agroDealerId){
            parent.displayDealerDetails(agroDealerId);
        }

        function saveFieldValue(field){
            var fieldValue = field.value;
            var fieldName = field.id;
            if(fieldValue.length>0){
                disableFieldEditing(field);
                if(ifFieldValueChanged(field,"tempField")){
                    //moduleProgressOn();
                    //save this field
                    var submitUrl = "<c:url value="../actions/actionUpdateAgroDealerAttribute.jsp"/>?agroDealerId=${param.agroDealerId}&fieldName="+fieldName+"&fieldValue=" + fieldValue;
                    var ajaxRequest = GetBrowserXMLHttpRequest();
                    // Create a function that will receive data sent from the server
                    ajaxRequest.onreadystatechange = function () {
                        if (ajaxRequest.readyState === 4) {
                            var response = ajaxRequest.responseText;
                            response = response.trim();
                            var resultList = response.split('|');
                            if (resultList.length > 1) {
                                var code = resultList[0];
                                var newValue = resultList[1];
                                if (code === '0') {
                                    //update successful, refresh satellite grid
                                    field.style.display = "none";
                                    updateHtmlField(field,newValue,"Html");
                                    //moduleProgressOff();
                                }else{
                                    //not successful with update, notify user
                                }
                            }
                        }
                    };
                    ajaxRequest.open("GET", submitUrl, true);
                    ajaxRequest.send(null);
                }else{
                    alert("Enter a value for this field.");
                }
            }
        }

        function dataLoadingStarted(grid_obj) {
            //parent is sub_confirmations.jsp
            moduleProgressOn();
        }

        function dataLoadingEnded(grid_obj) {
            //parent is sub_confirmations.jsp
            //clearSatelliteCheckBoxes(0);
            //parent is sub_confirmations.jsp
            moduleProgressOff();
        }


        function moduleProgressOn() {
            //parent is sub_confirmations.jsp
            parent.moduleProgressOn();
        }

        function moduleProgressOff() {
            //parent is sub_confirmations.jsp
            parent.moduleProgressOff();
        }
    </script>

</head>
<c:url var="iconBase" value="/images"/>
<body onload="doOnLoad();" style="cursor:default; background-color:#e6f5fb;"  background="<c:url value="/images/body_white.gif"/>" marginwidth="0" marginheight="0">
<div id="toolbarObj"></div>
<input type="hidden" id="tempField" name="tempField" value="0"/>
<table class="infotableborder" width="100%" border="0" cellspacing="0" cellpadding="0">
    <tr>
        <td>
            <table class="infotable" width="100%" border="0" cellspacing="0" cellpadding="2">
                <tr>
                    <td valign="top" width="40"><img src="<c:url value="/images/icons/biginfo.gif"/>"
                                                     width="30"
                                                     height="22"></td>
                    <td colspan="3"><b>${agroDealer.organizationName} details.</b></td>
                </tr>
                <tr>
                    <td style="width: 20px;"></td>
                    <td style="width: 15%;" ><label for="organizationName">
                        <a style="cursor:hand;" onclick="enableFieldEditing('organizationName')"
                           title="Click here to edit the SME retailer name">SME Retailer Name:</a></label></td>
                    <td id="organizationNameHtml">${agroDealer.organizationName}</td>
                    <td>
                        <input style="display: none;"
                               onblur="saveFieldValue(this);"
                               onkeypress="saveFieldOnEnter(event);"
                               class="textfield_effect"
                               onfocus="highlight(event);"
                               type="text"
                               name="organizationName"
                               id="organizationName"
                               value="${agroDealer.organizationName}" size="50">
                    </td>
                </tr>
                <tr>
                    <td style="width: 20px;"></td>
                    <td style="width: 15%;" ><label for="organizationCode">
                        <a style="cursor:hand;" onclick="enableFieldEditing('organizationCode')"
                           title="Click here to edit the SME retailer code">SME Retailer Code:</a></label></td>
                    <td id="locationCodeHtml">${agroDealer.organizationCode}</td>
                    <td>
                        <input style="display: none;"
                               onblur="saveFieldValue(this);"
                               onkeypress="saveFieldOnEnter(event);"
                               class="textfield_effect"
                               onfocus="highlight(event);"
                               type="text"
                               name="organizationCode"
                               id="organizationCode"
                               value="${agroDealer.organizationCode}" size="50">
                    </td>
                </tr>
                <tr>
                    <td style="width: 20px;"></td>
                    <td style="width: 15%;" ><label for="pointOfContact">
                        <a style="cursor:hand;" onclick="enableFieldEditing('pointOfContact')"
                           title="Click here to edit the location POC">Point of Contact:</a></label></td>
                    <td id="pointOfContactHtml">${agroDealer.pointOfContact}</td>
                    <td>
                        <input style="display: none;"
                               onblur="saveFieldValue(this);"
                               onkeypress="saveFieldOnEnter(event);"
                               class="textfield_effect"
                               onfocus="highlight(event);"
                               type="text"
                               name="pointOfContact"
                               id="pointOfContact"
                               value="${agroDealer.pointOfContact}" size="50">
                    </td>
                </tr>
                <tr>
                    <td style="width: 20px;"></td>
                    <td style="width: 15%;" ><label for="pointOfContactNumber">
                        <a style="cursor:hand;" onclick="enableFieldEditing('pointOfContactNumber')"
                           title="Click here to edit the location code">Point of Contact Number:</a></label></td>
                    <td id="pointOfContactNumberHtml">${agroDealer.pointOfContactNumber}</td>
                    <td>
                        <input style="display: none;"
                               onblur="saveFieldValue(this);"
                               onkeypress="saveFieldOnEnter(event);"
                               class="textfield_effect"
                               onfocus="highlight(event);"
                               type="text"
                               name="pointOfContactNumber"
                               id="pointOfContactNumber"
                               value="${agroDealer.pointOfContactNumber}" size="50">
                    </td>
                </tr>
                <tr>
                    <td style="width: 20px;"></td>
                    <td style="width: 15%;" ><label for="pointOfContactEmail">
                        <a style="cursor:hand;" onclick="enableFieldEditing('pointOfContactEmail')"
                           title="Click here to edit the location code">Point of Contact Email:</a></label></td>
                    <td id="pointOfContactEmailHtml">${agroDealer.pointOfContactEmail}</td>
                    <td>
                        <input style="display: none;"
                               onblur="saveFieldValue(this);"
                               onkeypress="saveFieldOnEnter(event);"
                               class="textfield_effect"
                               onfocus="highlight(event);"
                               type="text"
                               name="pointOfContactEmail"
                               id="pointOfContactEmail"
                               value="${agroDealer.pointOfContactEmail}" size="50">
                    </td>
                </tr>
                <c:choose>
                    <c:when test="${headOffice.active}">
                        <tr>
                            <td style="width: 20px;"></td>
                            <td style="width: 15%;">
                                <a style="cursor:hand;"
                                   onclick="enableFieldEditing('headOffice.street')"
                                   title="Click here to edit the location street">Street:</a></td>
                            <td id="headOffice.streetHtml">
                                    ${headOffice.street}
                            </td>
                            <td>
                                <input style="display: none;"
                                       onblur="saveFieldValue(this);"
                                       onkeypress="saveFieldOnEnter(event);"
                                       class="textfield_effect"
                                       onfocus="highlight(event);"
                                       type="text"
                                       name="headOffice.street"
                                       id="headOffice.street"
                                       value="${headOffice.street}" size="50">
                            </td>
                        </tr>
                        <tr>
                            <td style="width: 20px;"></td>
                            <td style="width: 15%;">
                                <a style="cursor:hand;"
                                   onclick="enableFieldEditing('townId')"
                                   title="Click here to select the SME retailer's town">Town:</a></td>
                            <td id="townIdHtml">
                                    ${headOffice.townName}
                            </td>
                            <td>
                                <select style="display: none;"
                                        onblur="saveFieldValue(this);"
                                        onkeypress="saveFieldOnEnter(event);"
                                        name="townId"
                                        id="townId">
                                    <option value="-1">Select Town</option>
                                    <c:forEach items="${towns}" var="town">
                                        <c:set var="selected" value=""/>
                                        <c:if test="${town.townId==headOffice.townId}">
                                            <c:set var="selected" value="SELECTED"/>
                                        </c:if>
                                        <option value="${town.townId}" ${selected}>${town.townName}</option>
                                    </c:forEach>
                                </select>
                            </td>
                        </tr>
                    </c:when>
                    <c:otherwise>
                        <tr>
                            <td style="width: 20px;"></td>
                            <td colspan="3" style="width: 15%;">
                                <a style="cursor:hand;"
                                   onclick="createNewLocation('${agroDealer.organizationId}')"
                                   title="Click here to select the location town">Generate New Location:</a></td>
                        </tr>
                    </c:otherwise>
                </c:choose>
                <tr>
                    <td colspan="4">
                        <hr width="100%" size="1" style="color:#1bb00b;" align="center">
                    </td>
                </tr>
                <tr>
                    <td style="width: 20px;"></td>
                    <td style="width: 15%;" ><label for="storageCapacity">
                        <a style="cursor:hand;" onclick="enableFieldEditing('storageCapacity')"
                           title="Click here to edit the location code">Storage Capacity:</a></label></td>
                    <td id="storageCapacityHtml">${agroDealer.storageCapacity}</td>
                    <td>
                        <input style="display: none;"
                               onblur="saveFieldValue(this);"
                               onkeypress="saveFieldOnEnter(event);"
                               class="textfield_effect"
                               onfocus="highlight(event);"
                               type="text"
                               name="storageCapacity"
                               id="storageCapacity"
                               value="${agroDealer.storageCapacity}" size="50">
                    </td>
                </tr>
                <tr>
                    <td style="width: 20px;"></td>
                    <td style="width: 15%;" ><label for="salesTurnOver">
                        <a style="cursor:hand;" onclick="enableFieldEditing('salesTurnOver')"
                           title="Click here to view the sales turnover">Sales Turnover:</a></label></td>
                    <td id="salesTurnOverHtml">K<fmt:formatNumber value="${agroDealer.turnOver}"/></td>
                    <td>
                        <input style="display: none;"
                               onblur="saveFieldValue(this);"
                               onkeypress="saveFieldOnEnter(event);"
                               class="textfield_effect"
                               onfocus="highlight(event);"
                               type="text"
                               name="salesTurnOver"
                               id="salesTurnOver"
                               value="${agroDealer.turnOver}" size="50">
                    </td>
                </tr>

                <tr>
                    <td style="width: 20px;"></td>
                    <td style="width: 15%;" ><label for="purchasesTurnOver">
                        <a style="cursor:hand;" onclick="enableFieldEditing('purchasesTurnOver')"
                           title="Click here to edit the turnover">Commodity Purchases Value:</a></label></td>
                    <td id="purchasesTurnOverHtml">${agroDealer.purchasesValue}</td>
                    <td>
                        <input style="display: none;"
                               onblur="saveFieldValue(this);"
                               onkeypress="saveFieldOnEnter(event);"
                               class="textfield_effect"
                               onfocus="highlight(event);"
                               type="text"
                               name="purchasesTurnOver"
                               id="purchasesTurnOver"
                               value="${agroDealer.purchasesValue}" size="50">
                    </td>
                </tr>
                

            </table>
        </td>
    </tr>
</table>
<div id="dealerLocationMap" style="width:100%;height:70%;position: relative;float: left;"></div>
</body>
