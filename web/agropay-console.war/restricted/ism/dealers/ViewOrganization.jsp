<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.views.Organization" %>
<%@ page import="com.ads.agropay.persistence.views.Town" %>
<%@ page import="com.ads.agropay.persistence.views.enums.OrganizationType" %>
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

        var barr = new Array();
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
            displayOrganizationServiceLinks(${param.organizationId})
        }

        function displayOrganizationServiceLinks(organizationId){

            var qString = "<c:url value="OrganizationServiceLinksGridData.jsp"/>?organizationId="+organizationId;
            if(dhxBranchesDataGridView){
                //do nothing
                dhxBranchesDataGridView.clearAll();
            }else{
                dhxBranchesDataGridView = new dhtmlXGridObject('serviceLinksGrid');
                dhxBranchesDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
                dhxBranchesDataGridView.setSkin("dhx_skyblue");
                dhxBranchesDataGridView.setHeader("<b>Organization Service Links</b>,#cspan,#cspan,#cspan,#cspan,#cspan");
                dhxBranchesDataGridView.attachHeader("#,&nbsp;,Organization,Relationship,Service");
                dhxBranchesDataGridView.setInitWidths("45,20,100,150,100,150");
                dhxBranchesDataGridView.setColTypes("ro,img,co,ro,ro,ro");
                dhxBranchesDataGridView.setColSorting("int,na,str,str,str,str");
                dhxBranchesDataGridView.setColAlign("right,left,left,left,left,left");
                dhxBranchesDataGridView.enablePaging(true, branchRecordsPerPage, branchPagesToDisplay, "fspPagingArea", true, "fspRecInfoArea");
                dhxBranchesDataGridView.setPagingSkin("bricks");
                dhxBranchesDataGridView.init();
                dhxBranchesDataGridView.attachEvent("onRowDblClicked", displayOrganizationEditor);
                dhxBranchesDataGridView.attachEvent("onRowSelect", displayOrganizationLocations);
                dhxBranchesDataGridView.attachEvent("onXLS", dataLoadingStarted);
                dhxBranchesDataGridView.attachEvent("onXLE", dataLoadingEnded);
            }
            if(organizationId!=0) {
                dhxBranchesDataGridView.loadXML(qString);
            }
        }

        function displayOrganizationEditor(organizationId, columnId){
            var srcURL = "<c:url value="editOrganization.jsp"/>?organizationId="+organizationId;
            dhxWins = new dhtmlXWindows();
            dhtmlxWin = dhxWins.createWindow("launchWinDialog", 0, 0, 500, 275);
            dhtmlxWin.attachURL(srcURL);
            dhtmlxWin.setText("Organization Edit");
            dhtmlxWin.button("park").hide();
            dhtmlxWin.centerOnScreen();
            dhtmlxWin.denyResize();

        }

        function displayOrganizationLocations(organizationId){

            var qString = "<c:url value="OrganizationLocationsGridData.jsp"/>?organizationId="+organizationId;
            if(dhxSatelliteDataGridView){
                //do nothing
                dhxSatelliteDataGridView.clearAll();
            }else{
                dhxSatelliteDataGridView = new dhtmlXGridObject('satelliteGrid');
                dhxSatelliteDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
                dhxSatelliteDataGridView.setSkin("dhx_skyblue");
                dhxSatelliteDataGridView.setColSorting("int,na,str,str,str,");
                dhxSatelliteDataGridView.setHeader("#,&nbsp;,Organization Satellites,Pending Payments,Payment Value,Change");
                dhxSatelliteDataGridView.setInitWidths("45,20,200,120,120,90");
                dhxSatelliteDataGridView.setColAlign("right,left,left,left,left,center");
                dhxSatelliteDataGridView.setColTypes("ro,img,ro,ro,ro,ch");
                dhxSatelliteDataGridView.init();
                dhxSatelliteDataGridView.attachEvent("onRowSelect", displaySatelliteSummary);
                dhxSatelliteDataGridView.attachEvent("onCheck", updateOrganizationServiceLink);
                dhxSatelliteDataGridView.attachEvent("onXLS", dataLoadingStarted);
                dhxSatelliteDataGridView.attachEvent("onXLE", dataLoadingEnded);
            }
            if(organizationId!=0) {
                dhxSatelliteDataGridView.loadXML(qString);
            }
        }

        function displaySatelliteSummary(rowId,columnId){

        }

        function moduleProgressOn() {
            //parent is sub_confirmations.jsp
            parent.moduleProgressOn();
        }

        function moduleProgressOff() {
            //parent is sub_confirmations.jsp
            parent.moduleProgressOff();
        }

        function updateOrganizationServiceLink(providerId, columnId,state){
            moduleProgressOn();
            var url = "<c:url value="actionUpdateOrganizationServiceLink.jsp"/>?organizationId=${param.organizationId}&providerId="+providerId+"&state="+state;
            var ajaxRequest = GetBrowserXMLHttpRequest();

            // Create a function that will receive data sent from the server
            ajaxRequest.onreadystatechange = function() {
                if (ajaxRequest.readyState == 4) {
                    var response = ajaxRequest.responseText;
                    response = response.trimAll();
                    var resultList = response.split('|');
                    if (resultList.length > 1) {
                        var code = resultList[0];
                        if (code == 0) {
                            //update successful, refresh satellite grid
                            displayOrganizationLocations(organizationId);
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

        function dataLoadingStarted(grid_obj) {
            //parent is sub_confirmations.jsp
            parent.moduleProgressOn();
        }

        function dataLoadingEnded(grid_obj) {
            //parent is sub_confirmations.jsp
            //clearSatelliteCheckBoxes(0);
            //parent is sub_confirmations.jsp
            parent.moduleProgressOff();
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
                    var submitUrl = "<c:url value="ActionUpdateOrganizationAttribute.jsp"/>?organizationId=${param.organizationId}&fieldName="+fieldName+"&fieldValue=" + fieldValue;
                    var ajaxRequest = GetBrowserXMLHttpRequest();
                    // Create a function that will receive data sent from the server
                    ajaxRequest.onreadystatechange = function () {
                        if (ajaxRequest.readyState == 4) {
                            var response = ajaxRequest.responseText;
                            response = response.trimAll();
                            var resultList = response.split('|');
                            if (resultList.length > 1) {
                                var code = resultList[0];
                                var newValue = resultList[1];
                                if (code == 0) {
                                    //update successful, refresh satellite grid
                                    field.style.display = "none";
                                    if(field.type.indexOf("select")>-1){
                                        //we have a select field
                                        newValue = field.options[field.selectedIndex].text;
                                    }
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
                }
            }else{
                alert("Enter a value for this field.");
            }
        }

    </script>
</head>
<body style="cursor:default" leftmargin="8" topmargin="8" marginwidth="0" marginheight="0">
<%
    try {

        Long organizationId = Long.valueOf((request.getParameter("organizationId")));
        Organization organization  = ConsoleApplicationCore.getInstance().getOrganizationResource().getOrganizationById(organizationId).getPayload();
        List<Town> towns = ConsoleApplicationCore.getInstance().getTownResource().getAllTowns().getPayload().getValues();
        long townId = organization.getLocation().getTownId();
        Town town = ConsoleApplicationCore.getInstance().getTownResource().getTownById(townId).getPayload();
        pageContext.setAttribute("currentTown", town);
        pageContext.setAttribute("organization", organization);
        pageContext.setAttribute("towns", towns);
        pageContext.setAttribute("widgetWidth", 47);
        pageContext.setAttribute("active", organization.getActive()?"Yes":"No");
        List<OrganizationType> types = new ArrayList<OrganizationType>();
        Collections.addAll(types, OrganizationType.values());

        pageContext.setAttribute("organizationTypes", types);
    } catch (Exception ex) {
        ex.printStackTrace();
    }

%>

<input type="hidden" id="tempField" name="tempField" value="0"/>
<table width="${widgetWidth}%" >
    <tr>
        <td valign="top" width="${widgetWidth}%">
            <table width="100%" border="0" cellspacing="0" cellpadding="0">
                <tr>
                    <td width="100%" colspan="2"><b>Organization Details</b></td>
                </tr>
            </table>
            <table id=ViewOrganizationBox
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
                                <td style="width: 40%;">
                                    <a style="cursor:hand;"
                                       onclick="enableFieldEditing('organizationName')"
                                       title="Click here to edit the organization name">Organization Name:</a></td>
                                <td valign="top" id="organizationNameHtml">${organization.organizationName}</td>
                                <td >
                                    <input style="display: none;"
                                           onblur="saveFieldValue(this);"
                                           onkeypress="saveFieldOnEnter(event);"
                                           class="textfield_effect"
                                           onfocus="highlight(event);"
                                           type="text"
                                           name="organizationName"
                                           id="organizationName"
                                           value="${organization.organizationName}" maxlength="50">
                                </td>
                            </tr>
                            <tr>
                                <td style="width:20px;"></td>
                                <td style="width: 40%; vertical-align: top;">
                                    <a style="cursor:hand;"
                                       onclick="enableFieldEditing('organizationDescription')"
                                       title="Click here to edit the organization name">Description:</a></td>
                                <td valign="top" id="organizationDescriptionHtml">${organization.description}</td>
                                <td>
                                    <input style="display: none;"
                                           onblur="saveFieldValue(this);"
                                           onkeypress="saveFieldOnEnter(event);"
                                           class="textfield_effect"
                                           onfocus="highlight(event);"
                                           type="text"
                                           name="organizationDescription"
                                           id="organizationDescription"
                                           value="${organization.description}" maxlength="50">
                                </td>
                            </tr>
                            <tr>
                                <td style="width: 20px;"></td>
                                <td style="width: 40%;" ><label for="organizationCode">
                                    <a style="cursor:hand;" onclick="enableFieldEditing('organizationCode')"
                                       title="Click here to edit the organization code">Organization Code:</a></label></td>
                                <td id="organizationCodeHtml">${organization.organizationCode}</td>
                                <td>
                                    <input style="display: none;"
                                           onblur="saveFieldValue(this);"
                                           onkeypress="saveFieldOnEnter(event);"
                                           onfocus="highlight(event);"
                                           type="text"
                                           name="organizationCode"
                                           id="organizationCode"
                                           value="${organization.organizationCode}" maxlength="50">
                                </td>
                            </tr>
                            <tr>
                                <td style="width: 20px;"></td>
                                <td style="width: 40%;" >
                                    <a style="cursor:hand;"
                                       onclick="enableFieldEditing('organizationType')"
                                       title="Click here to edit the organization type">Organization Type:</a>
                                </td>
                                <td id="organizationTypeHtml">${organization.organizationType.name}</td>
                                <td>
                                    <select style="display: none;"
                                            onblur="saveFieldValue(this);"
                                            onkeypress="saveFieldOnEnter(event);"
                                            name="organizationType"
                                            id="organizationType">
                                        <option value="-1">Select Type</option>
                                        <c:forEach items="${organizationTypes}" var="type">
                                            <c:set var="selected" value=""/>
                                            <c:if test="${type==organization.organizationType}">
                                                <c:set var="selected" value="SELECTED"/>
                                            </c:if>
                                            <option value="${type.type}" ${selected}>${type.name}</option>
                                        </c:forEach>
                                    </select>
                                </td>
                            </tr>
                            <tr>
                                <td style="width: 20px;"></td>
                                <td style="width: 40%;">
                                    <a style="cursor:hand;"
                                       onclick="enableFieldEditing('organizationTown')"
                                       title="Click here to select the organization town">Town:</a></td>
                                <td id="organizationTownHtml">${currentTown.townName}</td>
                                <td>
                                    <select style="display: none;"
                                            onblur="saveFieldValue(this);"
                                            onkeypress="saveFieldOnEnter(event);"
                                            name="organizationTown"
                                            id="organizationTown">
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
                                <td style="width: 40%;"><a style="cursor:hand;" onclick="enableFieldEditing('organizationStatus')"
                                                           title="Click here to edit the organization status capacity">Active:</a></td>
                                <td id="organizationStatusHtml">${active}</td>
                                <td>
                                    <select style="display: none;"
                                            onblur="saveFieldValue(this);"
                                            onkeypress="saveFieldOnEnter(event);"
                                            style="width:100px"
                                            id="organizationStatus"
                                            name="organizationStatus"
                                            size="1">
                                        <c:choose>
                                            <c:when test="${organization.active}">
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

<div id="serviceLinksGrid" style="width:${widgetWidth}%;height:60%;background-color:white;position: relative;float: left;"></div>
<div id="satelliteGrid" style="width:${widgetWidth+5}%;height:60%;background-color:white;position: relative;float: left;"></div>
<div id="fspPagingArea"></div>
<div id="fspRecInfoArea"></div>

</body>
<script type="text/javascript">
    displayOrganizationServiceLinks(${param.organizationId});
    displayOrganizationLocations(0);
</script>
</html>