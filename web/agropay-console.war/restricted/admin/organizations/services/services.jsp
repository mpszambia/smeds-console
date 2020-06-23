<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.views.Organization" %>
<%@ page import="com.ads.agropay.persistence.views.Town" %>
<%@ page import="java.util.List" %>
<%@ page contentType="text/html" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<%
    Long organizationId = Long.valueOf(request.getParameter("organizationId"));
    Organization organization = ConsoleApplicationCore.getInstance().getOrganizationResource().getOrganizationById(organizationId).getPayload();
    List<Town> towns = ConsoleApplicationCore.getInstance().getTownResource().getAllTowns().getPayload().getValues();

    pageContext.setAttribute("organization", organization);
    pageContext.setAttribute("widgetWidth", 100);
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
    <script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.js"/>"></script>
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/layout/codebase/skins/dhtmlxlayout_dhx_skyblue.css"/>">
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
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_group.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_form.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgridcell.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/excells/dhtmlxgrid_excell_combo.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/excells/dhtmlxgrid_excell_grid.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_start.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxcommon.js"/>"></script>
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">
    <script type="text/javascript">

        var dhxTabbar,applicationLayout,dhxToolbar, dhtmlxWin, dhxWins,dhxServiceContractsGridView ,dhxServicesDataGridView, dhxLocationServiceProviderGridView, dhxLayout;
        var satelliteRecordsPerPage = 200;
        var satellitePagesToDisplay = 10;

        var branchRecordsPerPage = 200;
        var branchPagesToDisplay = 10;
        var createLinkageCheckboxColumn = 7;
        var selectedOrganizations = 0;

        function doOnLoad() {
            applicationLayout = new dhtmlXLayoutObject(document.body, '2E');
            setupGridToolbar();
            setupServicesGrid(${param.organizationId});
            setupServiceContractsGrid();
        }


        function setupServicesGrid(organizationId){
            var qString = "<c:url value="services_grid_data.jsp"/>?organizationId="+organizationId;
            try {
                if (dhxServicesDataGridView) {
                    //do nothing
                    dhxServicesDataGridView.clearAll();
                } else {
                    applicationLayout.cells("a").hideHeader();
                    applicationLayout.cells("a").setHeight(200);
                    //attach a grid to the layout
                    dhxServicesDataGridView = applicationLayout.cells("a").attachGrid();

                    dhxServicesDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
                    dhxServicesDataGridView.setSkin("dhx_skyblue");
                    dhxServicesDataGridView.setHeader("#,&nbsp;,Service,Type,UOM, Price, Catalog,Date");
                    dhxServicesDataGridView.setColSorting("int,na,str,str,str,str,date,str");
                    dhxServicesDataGridView.setInitWidths("45,20,200,100,70,70,120,*");
                    dhxServicesDataGridView.setColAlign("right,left,left,left,center,center,left");
                    dhxServicesDataGridView.setColTypes("ro,img,ro,ro,ro,ro,ro,ro");
                    dhxServicesDataGridView.init();

                    dhxServicesDataGridView.attachEvent("onRowSelect", displayServiceContracts);
                    dhxServicesDataGridView.attachEvent("onXLS", dataLoadingStarted);
                    dhxServicesDataGridView.attachEvent("onXLE", dataLoadingEnded);
                }

                dhxServicesDataGridView.loadXML(qString);
                dhxServicesDataGridView.groupBy(3);// the grid is grouped by the 4th column
                dhxServicesDataGridView.collapseAllGroups();
            }catch(err) {
                alert(err.message);
            }
        }

        function displayServiceContracts(serviceId){
            var qString = "<c:url value="service_contracts_grid_data.jsp"/>?serviceId="+serviceId;
            if(dhxServiceContractsGridView){
                dhxServiceContractsGridView.loadXML(qString);
                dhxServiceContractsGridView.groupBy(3);// the grid is grouped by the 4th column
                dhxServiceContractsGridView.collapseAllGroups();
            }
        }

        function setupServiceContractsGrid(){
            try {
                if (dhxServiceContractsGridView) {
                    //do nothing
                    dhxServiceContractsGridView.clearAll();
                } else {
                    //attach a grid to the layout
                    applicationLayout.cells("b").setText("Service Contracts");
                    dhxServiceContractsGridView = applicationLayout.cells("b").attachGrid();
                    dhxServiceContractsGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
                    dhxServiceContractsGridView.setSkin("dhx_skyblue");
                    dhxServiceContractsGridView.setHeader("#,&nbsp;,Service,Type,Status, Price, Sundicated,Date");
                    dhxServiceContractsGridView.setColSorting("int,na,str,str,str,str,date,str");
                    dhxServiceContractsGridView.setInitWidths("45,20,200,250,70,70,120,*");
                    dhxServiceContractsGridView.setColAlign("right,left,left,left,center,center,left");
                    dhxServiceContractsGridView.setColTypes("ro,img,ro,ro,ro,ro,ro,ro");
                    dhxServiceContractsGridView.init();

                    dhxServiceContractsGridView.attachEvent("onRowSelect", displayServiceContracts);
                    dhxServiceContractsGridView.attachEvent("onXLS", dataLoadingStarted);
                    dhxServiceContractsGridView.attachEvent("onXLE", dataLoadingEnded);
                }

            }catch(err) {
                alert(err.message);
            }
        }

        function dataLoadingEnded(grid_obj) {
            if(dhxServicesDataGridView.getRowsNum()>0) {
                //dhxOrganizationsDataGridView.setColLabel(createLinkageCheckboxColumn, "<img src='<c:url value="/dhtmlx/datagrid/codebase/imgs/item_chk0.gif" />'> Select All");
            }
            moduleProgressOff();
        }

        function setupGridToolbar(){

            dhxToolbar = applicationLayout.cells("a").attachToolbar();
            dhxToolbar.setIconsPath("<c:url value="/images/icons/" />");
            dhxToolbar.setSkin('dhx_skyblue');

            dhxToolbar.addButton('btnRefresh', 1, "Refresh", "refresh.png", "refresh.png");
            dhxToolbar.setItemToolTip('btnRefresh', 'Refresh the list');
            dhxToolbar.addSeparator("sep", 2);

            dhxToolbar.attachEvent("onClick", onButtonClick);

            return true;
        }

        function onButtonClick(buttonId) {
            if (buttonId === 'btnRefresh') {
                setupServicesGrid(${param.organizationId})
            }
        }




        function refreshParentGrid() {
            displayLocationFSPGrid(${param.locationId})
        }

        function displayLocationFSPGrid(locationId){

            var qString = "<c:url value="../locationServiceProvidersGridData.jsp"/>?locationId="+locationId;
            if(dhxLocationServiceProviderGridView){
                //do nothing
                dhxLocationServiceProviderGridView.clearAll();
            }else{
                dhxLocationServiceProviderGridView = new dhtmlXGridObject('fspGrid');
                dhxLocationServiceProviderGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
                dhxLocationServiceProviderGridView.setSkin("dhx_skyblue");
                dhxLocationServiceProviderGridView.setHeader("<b>Location Service Providers</b>,#cspan,#cspan,#cspan,#cspan");
                dhxLocationServiceProviderGridView.attachHeader("#,&nbsp;,Provider,Branch Name,Service");
                dhxLocationServiceProviderGridView.setInitWidths("45,20,100,110,120");
                dhxLocationServiceProviderGridView.setColTypes("ro,img,ro,ro,ro");
                dhxLocationServiceProviderGridView.setColSorting("int,na,str,str,str");
                dhxLocationServiceProviderGridView.setColAlign("right,left,left,left,left");
                dhxLocationServiceProviderGridView.enablePaging(true, branchRecordsPerPage, branchPagesToDisplay, "fspPagingArea", true, "fspinfoArea");
                dhxLocationServiceProviderGridView.setPagingSkin("bricks");
                dhxLocationServiceProviderGridView.init();
                dhxLocationServiceProviderGridView.attachEvent("onRowDblClicked", displayLocationEditor);
                dhxLocationServiceProviderGridView.attachEvent("onRowSelect", displayLocationSatellites);
                dhxLocationServiceProviderGridView.attachEvent("onXLS", dataLoadingStarted);
                dhxLocationServiceProviderGridView.attachEvent("onXLE", dataLoadingEnded);
            }
            if(locationId!==0) {
                dhxLocationServiceProviderGridView.loadXML(qString);
            }
        }


        function updateDealerBusinessLink(recipientId, columnId,state){

            var url = "<c:url value="../actions/actionUpdateDealerBusinessLink.jsp"/>?organizationId=${param.organizationId}&recipientId="+recipientId+"&state="+state;
            var ajaxRequest = GetBrowserXMLHttpRequest();
            moduleProgressOn();
            // Create a function that will receive data sent from the server
            ajaxRequest.onreadystatechange = function() {
                if (ajaxRequest.readyState === 4) {
                    var response = ajaxRequest.responseText;
                    response = response.trim();
                    var resultList = response.split('|');
                    if (resultList.length > 1) {
                        var code = resultList[0];
                        if (code === 0) {
                            //update successful, refresh satellite grid
                            moduleProgressOff();
                            reloadMe(${param.organizationId});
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

        function createNewLocation(organizationId){
            if(organizationId>0){
                //save this field
                var submitUrl = "<c:url value="../actions/actionCreateRetailOutlet.jsp"/>?organizationId=${param.organizationId}";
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
                                reloadMe(organizationId);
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

        function reloadMe(organizationId){
            parent.displayDealerDetails(organizationId);
        }

        function saveFieldValue(field){
            var fieldValue = field.value;
            var fieldName = field.id;
            if(fieldValue.length>0){
                disableFieldEditing(field);
                if(ifFieldValueChanged(field,"tempField")){
                    //moduleProgressOn();
                    //save this field
                    var submitUrl = "<c:url value="../actions/actionUpdateAgroDealerAttribute.jsp"/>?organizationId=${param.organizationId}&fieldName="+fieldName+"&fieldValue=" + fieldValue;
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
<body onload="doOnLoad();" style="cursor:default;" marginwidth="0" marginheight="0">
<br>
<div id="fspPagingArea"></div>
<div id="fspinfoArea"></div>

</body>
