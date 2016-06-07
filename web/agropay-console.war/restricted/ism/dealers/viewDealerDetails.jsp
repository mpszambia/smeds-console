<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.views.AgroDealer" %>
<%@ page import="com.ads.agropay.persistence.views.Town" %>
<%@ page import="java.util.List" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<%
    Long agroDealerId = Long.valueOf(request.getParameter("agroDealerId"));
    AgroDealer agroDealer = ConsoleApplicationCore.getInstance().getAgroDealerResource().getAgroDealerById(agroDealerId).getPayload();
    List<Town> towns = ConsoleApplicationCore.getInstance().getTownResource().getAllTowns().getPayload().getValues();

    pageContext.setAttribute("agroDealer", agroDealer);
    pageContext.setAttribute("widgetWidth", 47);
    pageContext.setAttribute("towns", towns);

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

    <script type="text/javascript">

        var dhtmlxWin, dhxWins,dhxSatelliteDataGridView,dhxBranchesDataGridView;
        var satelliteRecordsPerPage = 200;
        var satellitePagesToDisplay = 10;

        var branchRecordsPerPage = 200;
        var branchPagesToDisplay = 10;

        function displayAgentPartners(agroDealerId){

            var qString = "<c:url value="dealerAgenciesGridData.jsp"/>?agroDealerId="+agroDealerId;
            if(dhxBranchesDataGridView){
                //do nothing
                dhxBranchesDataGridView.clearAll();
            }else{
                dhxBranchesDataGridView = new dhtmlXGridObject('partnersGrid');
                dhxBranchesDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
                dhxBranchesDataGridView.setSkin("dhx_skyblue");
                dhxBranchesDataGridView.setHeader("<b>${agroDealer.organizationName} Business Links</b>,#cspan,#cspan,#cspan,#cspan,#cspan");
                dhxBranchesDataGridView.attachHeader("#,&nbsp;,Location,Provider,Service");
                dhxBranchesDataGridView.setInitWidths("45,20,100,150,150");
                dhxBranchesDataGridView.setColTypes("ro,img,co,ro,ro");
                dhxBranchesDataGridView.setColSorting("int,na,str,str,str");
                dhxBranchesDataGridView.setColAlign("right,left,left,left,left");
                dhxBranchesDataGridView.enablePaging(true, branchRecordsPerPage, branchPagesToDisplay, "fspPagingArea", true, "fspRecInfoArea");
                dhxBranchesDataGridView.setPagingSkin("bricks");
                dhxBranchesDataGridView.init();
                /* dhxBranchesDataGridView.attachEvent("onRowDblClicked", displayLocationEditor);
                 dhxBranchesDataGridView.attachEvent("onRowSelect", displayAgentFarmers);
                 dhxBranchesDataGridView.attachEvent("onXLS", dataLoadingStarted);
                 dhxBranchesDataGridView.attachEvent("onXLE", dataLoadingEnded);*/
            }
            if(agroDealerId!=0) {
                dhxBranchesDataGridView.loadXML(qString);
            }
        }

        function displayAvailablePartners(agroDealerId){

            var qString = "<c:url value="dealerAvailablePartnersGridData.jsp"/>?agroDealerId="+agroDealerId;
            if(dhxSatelliteDataGridView){
                //do nothing
                dhxSatelliteDataGridView.clearAll();
            }else{
                dhxSatelliteDataGridView = new dhtmlXGridObject('availablePartnersGrid');
                dhxSatelliteDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
                dhxSatelliteDataGridView.setSkin("dhx_skyblue");
                dhxSatelliteDataGridView.setHeader("<b>${agroDealer.organizationName} Available Partners</b>,#cspan,#cspan,#cspan,#cspan,#cspan,#cspan");
                dhxSatelliteDataGridView.attachHeader("#,&nbsp;,Organization,Linkages, Contracts, Registered On,Link Now");
                dhxSatelliteDataGridView.setColSorting("int,na,str,str,str,date,str");
                dhxSatelliteDataGridView.setInitWidths("45,20,200,70,70,120,*");
                dhxSatelliteDataGridView.setColAlign("right,left,left,center,center,left,center");
                dhxSatelliteDataGridView.setColTypes("ro,img,ro,ro,ro,ro,ch");
                dhxSatelliteDataGridView.init();
                dhxSatelliteDataGridView.attachEvent("onRowSelect", displaySatelliteSummary);
                 dhxSatelliteDataGridView.attachEvent("onCheck", updateDealerBusinessLink);
                 dhxSatelliteDataGridView.attachEvent("onXLS", dataLoadingStarted);
                 dhxSatelliteDataGridView.attachEvent("onXLE", dataLoadingEnded);
            }
            if(agroDealerId!=0) {
                dhxSatelliteDataGridView.loadXML(qString);
            }
        }


        function displayAgentFarmers(agroDealerId){

            var qString = "<c:url value="dealerFarmersGridData.jsp"/>?agroDealerId="+agroDealerId;
            if(dhxSatelliteDataGridView){
                //do nothing
                dhxSatelliteDataGridView.clearAll();
            }else{
                dhxSatelliteDataGridView = new dhtmlXGridObject('availablePartnersGrid');
                dhxSatelliteDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
                dhxSatelliteDataGridView.setSkin("dhx_skyblue");
                dhxSatelliteDataGridView.setColSorting("int,na,str,str,str,");
                dhxSatelliteDataGridView.setHeader("<b>${agroDealer.organizationName} Available Links</b>,#cspan,#cspan,#cspan,#cspan,#cspan");
                dhxSatelliteDataGridView.attachHeader("#,&nbsp;,Location Satellites,Pending Payments,Payment Value,Change");
                dhxSatelliteDataGridView.setInitWidths("45,20,200,120,120,90");
                dhxSatelliteDataGridView.setColAlign("right,left,left,left,left,center");
                dhxSatelliteDataGridView.setColTypes("ro,img,ro,ro,ro,ch");
                dhxSatelliteDataGridView.init();
                /*dhxSatelliteDataGridView.attachEvent("onRowSelect", displaySatelliteSummary);
                 dhxSatelliteDataGridView.attachEvent("onCheck", updateDealerBusinessLink);
                 dhxSatelliteDataGridView.attachEvent("onXLS", dataLoadingStarted);
                 dhxSatelliteDataGridView.attachEvent("onXLE", dataLoadingEnded);*/
            }
            if(agroDealerId!=0) {
                dhxSatelliteDataGridView.loadXML(qString);
            }
        }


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
                dhxBranchesDataGridView.enablePaging(true, branchRecordsPerPage, branchPagesToDisplay, "fspPagingArea", true, "fspRecInfoArea");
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
                dhxSatelliteDataGridView.attachEvent("onCheck", updateDealerBusinessLink);
                dhxSatelliteDataGridView.attachEvent("onXLS", dataLoadingStarted);
                dhxSatelliteDataGridView.attachEvent("onXLE", dataLoadingEnded);
            }
            if(locationId!=0) {
                dhxSatelliteDataGridView.loadXML(qString);
            }
        }

        function displaySatelliteSummary(rowId,columnId){

        }


        function updateDealerBusinessLink(providerId, columnId,state){
            moduleProgressOn();
            var url = "<c:url value="actions/actionUpdateDealerBusinessLink.jsp"/>?agroDealerId=${param.agroDealerId}&providerId="+providerId+"&state="+state;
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

        function createNewLocation(agroDealerId){
            if(agroDealerId>0){
                //save this field
                var submitUrl = "<c:url value="actions/actionCreateRetailOutlet.jsp"/>?agroDealerId=${param.agroDealerId}";
                var ajaxRequest = GetBrowserXMLHttpRequest();
                // Create a function that will receive data sent from the server
                ajaxRequest.onreadystatechange = function () {
                    if (ajaxRequest.readyState == 4) {
                        moduleProgressOff();
                        var response = ajaxRequest.responseText;
                        response = response.trimAll();
                        var resultList = response.split('|');
                        if (resultList.length > 1) {
                            var code = resultList[0];
                            var newValue = resultList[1];
                            if (code == 0) {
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
                    var submitUrl = "<c:url value="actions/actionUpdateAgroDealerAttribute.jsp"/>?agroDealerId=${param.agroDealerId}&fieldName="+fieldName+"&fieldValue=" + fieldValue;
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
<body style="cursor:default" background="<c:url value="/images/body_white.gif"/>" leftmargin="0" topmargin="0"
      marginwidth="0" marginheight="0">
<table class="infotableborder" width="60%" border="0" cellspacing="0" cellpadding="0">
    <input type="hidden" id="tempField" name="tempField" value="0"/>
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
                           title="Click here to edit the dealer name">Dealer Name:</a></label></td>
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
                           title="Click here to edit the dealer code">Dealer Code:</a></label></td>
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
                    <td style="width: 15%;" ><label for="turnOver">
                        <a style="cursor:hand;" onclick="enableFieldEditing('turnOver')"
                           title="Click here to edit the turnover">Turnover:</a></label></td>
                    <td id="turnOverHtml">${agroDealer.turnOver}</td>
                    <td>
                        <input style="display: none;"
                               onblur="saveFieldValue(this);"
                               onkeypress="saveFieldOnEnter(event);"
                               class="textfield_effect"
                               onfocus="highlight(event);"
                               type="text"
                               name="turnOver"
                               id="turnOver"
                               value="${agroDealer.turnOver}" size="50">
                    </td>
                </tr>
                <c:choose>
                    <c:when test="${agroDealer.headOffice.valid}">
                        <tr>
                            <td style="width: 20px;"></td>
                            <td style="width: 15%;">
                                <a style="cursor:hand;"
                                   onclick="enableFieldEditing('headOffice.street')"
                                   title="Click here to edit the location street">Street:</a></td>
                            <td id="headOffice.streetHtml">
                                    ${agroDealer.headOffice.street}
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
                                       value="${agroDealer.headOffice.street}" size="50">
                            </td>
                        </tr>
                        <tr>
                            <td style="width: 20px;"></td>
                            <td style="width: 15%;">
                                <a style="cursor:hand;"
                                   onclick="enableFieldEditing('townId')"
                                   title="Click here to select the agro-dealer's town">Town:</a></td>
                            <td id="townIdHtml">
                                    ${agroDealer.headOffice.townName}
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
                                        <c:if test="${town.townId==agroDealer.headOffice.townId}">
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
            </table>
        </td>
    </tr>
</table>
<br>

<div id="availablePartnersGrid" style="width:${widgetWidth}%;height:60%;background-color:white;position: relative;float: left;"></div>
<div id="partnersGrid" style="width:${widgetWidth}%;height:60%;background-color:white;position: relative;float: left;"></div>
<div id="fspPagingArea"></div>
<div id="fspRecInfoArea"></div>
<script type="text/javascript">
    displayAvailablePartners(${param.agroDealerId});
    displayAgentPartners(${param.agroDealerId});
    //displayAgentFarmers(${param.agroDealerId});
</script>
</body>
