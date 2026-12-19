<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.security.views.Location" %>
<%@ page import="com.ads.agropay.persistence.views.Organization" %>
<%@ page import="com.ads.agropay.persistence.views.Town" %>
<%@ page import="com.ads.agropay.persistence.views.enums.LocationType" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.Collections" %>
<%@ page import="java.util.List" %>

<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="dateFormat" value="dd MMM yyyy"/>

<html>
<head>
    <title>ADS - View ROD</title>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <style>
        .findercontexttable {
            border-left: 10px #F7F7FF solid;
            border-top: 5px #F7F7FF solid;
            border-bottom: 5px #F7F7FF solid;
            background-color: #F7F7FF;
        }

        .findercontexttableborder {
            border-left: 1px #9CBEE7 solid;

            border-top: 1px #9CBEE7 solid;
            border-bottom: 1px #9CBEE7 solid;
        }
    </style>
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlx.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/windows/codebase/skins/dhtmlxwindows_dhx_skyblue.css"/>">

    <script src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
    <script src="<c:url value="/dhtmlx/dhtmlx.js"/>"></script>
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

    <script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgridcell.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/excells/dhtmlxgrid_excell_combo.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/excells/dhtmlxgrid_excell_grid.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_start.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>

    <script language="javascript">

        var dhtmlxWin, dhxWins,dhxSatelliteDataGridView,dhxBranchesDataGridView;
        var satelliteRecordsPerPage = 200;
        var satellitePagesToDisplay = 10;

        var branchRecordsPerPage = 200;
        var branchPagesToDisplay = 10;

        function launchDHXWindow(w, h, srcURL, resizable, title) {
            dhxWins = new dhtmlXWindows();
            dhtmlxWin = dhxWins.createWindow("launchWinDialog", 0, 0, w, h);
            dhtmlxWin.attachURL(srcURL);
            dhtmlxWin.setText(title);
            dhtmlxWin.button("park").hide();
            dhtmlxWin.centerOnScreen();
            //        dhtmlxWin.enableAutoViewport(true);
            if (resizable)
                dhtmlxWin.allowResize();
            else
                dhtmlxWin.denyResize();
        }

        function refreshParentGrid() {
            displayLocationFSPGrid(${param.locationId})
        }

        function displayLocationFSPGrid(locationId){

            var qString = "<c:url value="locationServiceProvidersGridData.jsp"/>?locationId="+locationId;
            if(dhxBranchesDataGridView){
                //do nothing
                dhxBranchesDataGridView.clearAll();
            }else{
                dhxBranchesDataGridView = new dhtmlXGridObject('fspGrid');
                dhxBranchesDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
                dhxBranchesDataGridView.setSkin("dhx_skyblue");
                dhxBranchesDataGridView.setHeader("<b>Location Service Providers</b>,#cspan,#cspan,#cspan,#cspan");
                dhxBranchesDataGridView.attachHeader("#,&nbsp;,Provider,Branch Name,Service");
                dhxBranchesDataGridView.setInitWidths("45,20,100,110,120");
                dhxBranchesDataGridView.setColTypes("ro,img,ro,ro,ro");
                dhxBranchesDataGridView.setColSorting("int,na,str,str,str");
                dhxBranchesDataGridView.setColAlign("right,left,left,left,left");
                dhxBranchesDataGridView.enablePaging(true, branchRecordsPerPage, branchPagesToDisplay, "fspPagingArea", true, "fspinfoArea");
                dhxBranchesDataGridView.setPagingSkin("bricks");
                dhxBranchesDataGridView.init();
                dhxBranchesDataGridView.attachEvent("onRowDblClicked", displayLocationEditor);
                dhxBranchesDataGridView.attachEvent("onRowSelect", displayLocationSatellites);
                dhxBranchesDataGridView.attachEvent("onXLS", dataLoadingStarted);
                dhxBranchesDataGridView.attachEvent("onXLE", dataLoadingEnded);
            }
            if(locationId!=0) {
                dhxBranchesDataGridView.loadXML(qString);
            }
        }

        function displayLocationEditor(locationId, columnId){
            var srcURL = "<c:url value="EditLocation.jsp"/>?locationId="+locationId;
            dhxWins = new dhtmlXWindows();
            dhtmlxWin = dhxWins.createWindow("launchWinDialog", 0, 0, 500, 275);
            dhtmlxWin.attachURL(srcURL);
            dhtmlxWin.setText("Location Edit");
            dhtmlxWin.button("park").hide();
            dhtmlxWin.centerOnScreen();
            dhtmlxWin.denyResize();

        }

        function displayLocationSatellites(locationId){

            var qString = "<c:url value="locationSatelliteGridData.jsp"/>?locationId="+locationId;
            if(dhxSatelliteDataGridView){
                //do nothing
                dhxSatelliteDataGridView.clearAll();
            }else{
                dhxSatelliteDataGridView = new dhtmlXGridObject('satelliteGrid');
                dhxSatelliteDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
                dhxSatelliteDataGridView.setSkin("dhx_skyblue");
                dhxSatelliteDataGridView.setColSorting("int,na,str,str,str,");
                dhxSatelliteDataGridView.setHeader("#,&nbsp;,Location Satellites,Pending Payments,Payment Value,Change");
                dhxSatelliteDataGridView.setInitWidths("45,20,200,120,120,90");
                dhxSatelliteDataGridView.setColAlign("right,left,left,left,left,center");
                dhxSatelliteDataGridView.setColTypes("ro,img,ro,ro,ro,ch");
                dhxSatelliteDataGridView.init();
                dhxSatelliteDataGridView.attachEvent("onRowSelect", displaySatelliteSummary);
                dhxSatelliteDataGridView.attachEvent("onCheck", updateLocationServiceLink);
                dhxSatelliteDataGridView.attachEvent("onXLS", dataLoadingStarted);
                dhxSatelliteDataGridView.attachEvent("onXLE", dataLoadingEnded);
            }
            if(locationId!=0) {
                dhxSatelliteDataGridView.loadXML(qString);
            }
        }

        function displaySatelliteSummary(rowId,columnId){

        }


        function updateLocationServiceLink(providerId, columnId,state){
            moduleProgressOn();
            var url = "<c:url value="actionUpdateLocationServiceLink.jsp"/>?locationId=${param.locationId}&providerId="+providerId+"&state="+state;
            var ajaxRequest = GetBrowserXMLHttpRequest();

            // Create a function that will receive data sent from the server
            ajaxRequest.onreadystatechange = function() {
                if (ajaxRequest.readyState == 4) {
                    var response = ajaxRequest.responseText;
                    response = response.trim();
                    var resultList = response.split('|');
                    if (resultList.length > 1) {
                        var code = resultList[0];
                        if (code == 0) {
                            //update successful, refresh satellite grid
                            displayLocationSatellites(locationId);
                            moduleProgressOff();
                        }else{
                            //not successful with update, notify user
                        }
                    }
                }
            };
            ajaxRequest.open("GET", url, true);
            ajaxRequest.send(null);
        }


        function clearSatelliteCheckBoxes(state){
            dhxSatelliteDataGridView.forEachRow(function(id){
                var cell = dhxSatelliteDataGridView.cells(id,5);
                if (cell.isCheckbox()){
                    cell.setValue(state);
                }
            });
        }
        /**
         *
         * @param rowID
         * @param cInd
         * @param state
         */
        function doOnSatelliteCheck(rowID,cInd,state){

        }

        function closeWindow() {
            dhtmlxWin.close();
        }

        function saveFieldValue(field){
            var fieldValue = field.value;
            var fieldName = field.id;
            if(fieldValue.length>0){
                disableFieldEditing(field);
                if(ifFieldValueChanged(field,"tempField")){
                    moduleProgressOn();
                    //save this field
                    var submitUrl = "<c:url value="ActionUpdateLocationAttribute.jsp"/>?locationId=${param.locationId}&fieldName="+fieldName+"&fieldValue=" + fieldValue;
                    var ajaxRequest = GetBrowserXMLHttpRequest();
                    // Create a function that will receive data sent from the server
                    ajaxRequest.onreadystatechange = function () {
                        if (ajaxRequest.readyState == 4) {
                            var response = ajaxRequest.responseText;
                            response = response.trim();
                            var resultList = response.split('|');
                            if (resultList.length > 1) {
                                var code = resultList[0];
                                var newValue = resultList[1];
                                if (code == 0) {
                                    //update successful, refresh satellite grid
                                    field.style.display = "none";
                                    updateHtmlField(field,newValue,"Html");
                                    moduleProgressOff();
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
<body style="cursor:default" leftmargin="8" topmargin="8" marginwidth="0" marginheight="0">
<%
    try {

        Long locationId = Long.valueOf((request.getParameter("locationId")));
        Location location  = ConsoleApplicationCore.getInstance().getLocationResource().getLocation(locationId).getPayload();
        List<Town> towns = ConsoleApplicationCore.getInstance().getTownResource().getAllTowns().getPayload().getValues();
        List<Organization> organizationList = ConsoleApplicationCore.getInstance().getOrganizationResource().getAllOrganizations().getPayload().getValues();
        long townId = location.getTownId();
        Town town = ConsoleApplicationCore.getInstance().getTownResource().getTownById(townId).getPayload();
        pageContext.setAttribute("currentTown", town);
        pageContext.setAttribute("location", location);
        pageContext.setAttribute("towns", towns);
        pageContext.setAttribute("organizations", organizationList);
        pageContext.setAttribute("widgetWidth", 47);
        pageContext.setAttribute("active", location.isActive()?"Yes":"No");
        List<LocationType> types = new ArrayList<LocationType>();
        Collections.addAll(types, LocationType.values());
        boolean depot = false;
        if(com.ads.agropay.persistence.views.enums.LocationType.resolve(location.getLocationType())==LocationType.HOLDING_DEPOT||
                com.ads.agropay.persistence.views.enums.LocationType.resolve(location.getLocationType())==LocationType.SATELLITE_DEPOT){
            depot = true;
        }
        pageContext.setAttribute("depot", depot);
        pageContext.setAttribute("locationTypes", types);
    } catch (Exception ex) {
        ex.printStackTrace();
    }

%>
<table width="${widgetWidth}%" >
    <input type="hidden" id="tempField" name="tempField" value="0"/>
    <tr>
        <td valign="top" width="${widgetWidth}%">
            <table width="100%" border="0" cellspacing="0" cellpadding="0">
                <tr>
                    <td width="100%" colspan="2"><b>Location Details</b></td>
                </tr>
            </table>
            <table id=ViewLocationBox
                   class="findercontexttableborder"
                   width="100%"
                   border="0" cellspacing="0" cellpadding="0">
                <tr>
                    <td>
                        <table class="findercontexttable" width="100%" border="0" cellspacing="0" cellpadding="2">
                            <tr>
                                <td style="width:20px;"><img
                                        src="<c:url value="/images/icons/information.png"/>" width="16" height="16">
                                </td>
                                <td style="width: 20%;">
                                    <a style="cursor:hand;"
                                       onclick="enableFieldEditing('locationName')"
                                       title="Click here to edit the location name">Location Name:</a></td>
                                <td id="locationNameHtml">${location.locationName}</td>
                                <td>
                                    <input style="display: none;"
                                           onblur="saveFieldValue(this);"
                                           onkeypress="saveFieldOnEnter(event);"
                                           class="textfield_effect"
                                           onfocus="highlight(event);"
                                           type="text"
                                           name="locationName"
                                           id="locationName"
                                           value="${location.locationName}" maxlength="50">
                                </td>
                            </tr>
                            <tr>
                                <td style="width: 20px;"></td>
                                <td style="width: 20%;" ><label for="locationCode">
                                    <a style="cursor:hand;" onclick="enableFieldEditing('locationCode')"
                                       title="Click here to edit the location code">Location Code:</a></label></td>
                                <td id="locationCodeHtml">${location.locationCode}</td>
                                <td>
                                    <input style="display: none;"
                                           onblur="saveFieldValue(this);"
                                           onkeypress="saveFieldOnEnter(event);"
                                           class="textfield_effect"
                                           onfocus="highlight(event);"
                                           type="text"
                                           name="locationCode"
                                           id="locationCode"
                                           value="${location.locationCode}" maxlength="50">
                                </td>
                            </tr>
                            <tr>
                                <td style="width: 20px;"></td>
                                <td style="width: 20%;">
                                    <a style="cursor:hand;"
                                       onclick="enableFieldEditing('locationOrganization')"
                                       title="Click here to select the location town">Organization:</a></td>
                                <td id="locationOrganizationHtml">${location.parentOrganizationName}</td>
                                <td>
                                    <select style="display: none;"
                                            onblur="saveFieldValue(this);"
                                            onkeypress="saveFieldOnEnter(event);"
                                            name="locationOrganization"
                                            id="locationOrganization">
                                        <option value="-1">Select Organization</option>
                                        <c:forEach items="${organizations}" var="organization">
                                            <c:set var="selected" value=""/>
                                            <c:if test="${organization.organizationId==location.parentOrganizationId}">
                                                <c:set var="selected" value="SELECTED"/>
                                            </c:if>
                                            <option value="${organization.organizationId}" ${selected}>${organization.organizationName}</option>
                                        </c:forEach>
                                    </select>
                                </td>
                            </tr>
                            <tr>
                                <td style="width: 20px;"></td>
                                <td style="width: 20%;" >
                                    <a style="cursor:hand;"
                                       onclick="enableFieldEditing('locationType')"
                                       title="Click here to edit the location type">Location Type:</a>
                                </td>
                                <td id="locationTypeHtml">${location.locationType.name}</td>
                                <td>
                                    <select style="display: none;"
                                            onblur="saveFieldValue(this);"
                                            onkeypress="saveFieldOnEnter(event);"
                                            name="locationType"
                                            id="locationType">
                                        <option value="-1">Select Type</option>
                                        <c:forEach items="${locationTypes}" var="type">
                                            <c:set var="selected" value=""/>
                                            <c:if test="${type==location.locationType}">
                                                <c:set var="selected" value="SELECTED"/>
                                            </c:if>
                                            <option value="${type.type}" ${selected}>${type.name}</option>
                                        </c:forEach>
                                    </select>
                                </td>
                            </tr>
                            <tr>
                                <td style="width: 20px;"></td>
                                <td style="width: 20%;">
                                    <a style="cursor:hand;"
                                       onclick="enableFieldEditing('locationTown')"
                                       title="Click here to select the location town">Town:</a></td>
                                <td id="locationTownHtml">${currentTown.townName}</td>
                                <td>
                                    <select style="display: none;"
                                            onblur="saveFieldValue(this);"
                                            onkeypress="saveFieldOnEnter(event);"
                                            name="locationTown"
                                            id="locationTown">
                                        <option value="-1">Select Town</option>
                                        <c:forEach items="${towns}" var="town">
                                            <c:set var="selected" value=""/>
                                            <c:if test="${town.townId==currentTown.townId}">
                                                <c:set var="selected" value="SELECTED"/>
                                            </c:if>
                                            <option value="${town.townId}" ${selected}>${town.townName}</option>
                                        </c:forEach>
                                    </select>
                                </td>
                            </tr>
                            <tr>
                                <td style="width: 20px;"></td>
                                <td style="width: 20%;"><a style="cursor:hand;" onclick="enableFieldEditing('locationStreet')"
                                                           title="Click here to edit the location street">Street:</a></td>
                                <td id="locationStreetHtml">${location.street}</td>
                                <td>
                                    <input style="display: none;"
                                           width="100"
                                           onblur="saveFieldValue(this);"
                                           onkeypress="saveFieldOnEnter(event);"
                                           class="textfield_effect"
                                           onfocus="highlight(event);"
                                           type="text"
                                           name="locationStreet"
                                           id="locationStreet"
                                           value="${location.street}"
                                           maxlength="100">
                                </td>
                            </tr>
                            <c:if test="${depot}">
                                <tr>
                                    <td style="width: 20px;"></td>
                                    <td style="width: 20%;" ><a style="cursor:hand;" onclick="enableFieldEditing('locationCapacity')"
                                                                title="Click here to edit the location capacity">Capacity:</a></td>
                                    <td id="locationCapacityHtml">${location.capacity}</td>
                                    <td>
                                        <input style="display: none;"
                                               onblur="saveFieldValue(this);"
                                               onkeypress="saveFieldOnEnter(event);"
                                               class="textfield_effect"
                                               onfocus="highlight(event);"
                                               type="text"
                                               name="locationCapacity"
                                               id="locationCapacity"
                                               value="${location.capacity}"
                                               maxlength="50">
                                    </td>
                                </tr>
                                <tr>
                                    <td style="width: 20px;"></td>
                                    <td style="width: 20%;" ><a style="cursor:hand;" onclick="enableFieldEditing('locationMinimum')"
                                                                title="Click here to edit the location minimum capacity">Min. Level:</a></td>
                                    <td id="locationMinimumHtml">${location.minLevel}</td>
                                    <td>
                                        <input style="display: none;"
                                               onblur="saveFieldValue(this);"
                                               onkeypress="saveFieldOnEnter(event);"
                                               class="textfield_effect"
                                               onfocus="highlight(event);"
                                               type="text"
                                               name="locationMinimum"
                                               id="locationMinimum"
                                               value="${location.minLevel}"
                                               maxlength="50">
                                    </td>
                                </tr>
                                <tr>
                                    <td style="width: 20px;"></td>
                                    <td style="width: 20%;" ><a style="cursor:hand;" onclick="enableFieldEditing('locationMaximum')"
                                                                title="Click here to edit the location maximum capacity">Max. Level:</a></td>
                                    <td id="locationMaximumHtml">${location.maxLevel}</td>
                                    <td>
                                        <input style="display: none;"
                                               onblur="saveFieldValue(this);"
                                               onkeypress="saveFieldOnEnter(event);"
                                               class="textfield_effect"
                                               onfocus="highlight(event);"
                                               type="text"
                                               name="locationMaximum"
                                               id="locationMaximum"
                                               value="${location.maxLevel}"
                                               maxlength="50">
                                    </td>
                                </tr>
                            </c:if>
                            <tr>
                                <td style="width: 20px;"></td>
                                <td style="width: 20%;"><a style="cursor:hand;" onclick="enableFieldEditing('locationStatus')"
                                                           title="Click here to edit the location status capacity">Active:</a></td>
                                <td id="locationStatusHtml">${active}</td>
                                <td>
                                    <select style="display: none;"
                                            onblur="saveFieldValue(this);"
                                            onkeypress="saveFieldOnEnter(event);"
                                            style="width:100px"
                                            id="locationStatus"
                                            name="locationStatus"
                                            size="1">
                                        <c:choose>
                                            <c:when test="${location.active}">
                                                <option value="true" SELECTED>Yes</option>
                                                <option value="false">No</option>
                                            </c:when>
                                            <c:otherwise>
                                                <option value="false" SELECTED>No</option>
                                                <option value="true" >Yes</option>
                                            </c:otherwise>
                                        </c:choose>
                                    </select>
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
            </table>
        </td>
    </tr>
</table>

<BR>

<div id="fspGrid" style="width:${widgetWidth}%;height:60%;background-color:white;position: relative;float: left;"></div>
<div id="satelliteGrid" style="width:${widgetWidth+5}%;height:60%;background-color:white;position: relative;float: left;"></div>
<div id="fspPagingArea"></div>
<div id="fspinfoArea"></div>

</body>
<script type="text/javascript">
    displayLocationFSPGrid(${param.locationId});
    displayLocationSatellites(0);
</script>
</html>