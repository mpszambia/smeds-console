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
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgridcell.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/excells/dhtmlxgrid_excell_combo.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/excells/dhtmlxgrid_excell_grid.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_start.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxcommon.js"/>"></script>
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">



    <script type="text/javascript">

        var dhxTabbar,applicationLayout,dhxToolbar, dhtmlxWin, dhxWins,dhxSatelliteDataGridView,dhxBranchesDataGridView, dhxLayout;
        var satelliteRecordsPerPage = 200;
        var satellitePagesToDisplay = 10;

        var branchRecordsPerPage = 200;
        var branchPagesToDisplay = 10;

        function doOnLoad() {
            applicationLayout = new dhtmlXLayoutObject(document.body, '2E');
            setupGridToolbar();
            setupPartnersGrid(${param.agroDealerId});
            setupAgentPartnerDendogram(${param.agroDealerId});
        }

        function setupAgentPartnerDendogram(){
            dhxLayout = applicationLayout.cells("b").attachLayout("1C");
            var graphUrl = "<c:url value="../actions/partnerDendogram.jsp?agroDealerId=${param.agroDealerId}"/>";
            dhxLayout.setSkin("dhx_skyblue");
            dhxLayout.cells("a").showHeader();
            dhxLayout.cells("a").setText("Business Linkage Graph");
            dhxLayout.cells("a").attachURL(graphUrl);

        }

        function setupPartnersGrid(agroDealerId){
            var qString = "<c:url value="dealerPartnersGridData.jsp"/>?agroDealerId="+agroDealerId;
            if(dhxSatelliteDataGridView){
                //do nothing
                dhxSatelliteDataGridView.clearAll();
            }else{
                <%--applicationLayout.cells("a").setText("${agroDealer.organizationName} Available Partners");--%>
                applicationLayout.cells("a").hideHeader();
                applicationLayout.cells("a").setHeight(200);
                dhxSatelliteDataGridView = applicationLayout.cells("a").attachGrid();
                dhxSatelliteDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
                dhxSatelliteDataGridView.setSkin("dhx_skyblue");
                <%--dhxSatelliteDataGridView.setHeader("<b>${agroDealer.organizationName} Available Partners</b>,#cspan,#cspan,#cspan,#cspan,#cspan,#cspan");--%>
                dhxSatelliteDataGridView.setHeader("#,&nbsp;,Organization,Linkages, Contracts, Registered On,Link Now");
                dhxSatelliteDataGridView.setColSorting("int,na,str,str,str,date,str");
                dhxSatelliteDataGridView.setInitWidths("45,20,200,70,70,120,*");
                dhxSatelliteDataGridView.setColAlign("right,left,left,center,center,left,center");
                dhxSatelliteDataGridView.setColTypes("ro,img,ro,ro,ro,ro,ch");
                dhxSatelliteDataGridView.init();
                dhxSatelliteDataGridView.attachEvent("onCheck", updateDealerBusinessLink);
                dhxSatelliteDataGridView.attachEvent("onXLS", dataLoadingStarted);
                dhxSatelliteDataGridView.attachEvent("onXLE", dataLoadingEnded);
            }
            if(agroDealerId!=0) {
                dhxSatelliteDataGridView.loadXML(qString);
            }
        }

        function setupGridToolbar(){

            dhxToolbar = applicationLayout.cells("a").attachToolbar();
            dhxToolbar.setIconsPath("<c:url value="/images/icons/" />");
            dhxToolbar.setSkin('dhx_skyblue');

            dhxToolbar.addButton('btnNewBank', 0, "New Bank", "id_card_add.gif", "id_card_add.gif");
            dhxToolbar.setItemToolTip('btnNewBank', 'Create a new bank');
            dhxToolbar.addSeparator("sep", 1);

            dhxToolbar.addButton('btnRefresh', 2, "Refresh", "refresh.png", "refresh.png");
            dhxToolbar.setItemToolTip('btnRefresh', 'Refresh the list');

            dhxToolbar.attachEvent("onClick", onButtonClick);

            return true;
        }

        function onButtonClick(buttonId) {
            if (buttonId == 'btnRefresh') {
                setupPartnersGrid(${param.agroDealerId})
            } else if (buttonId == 'btnNewBank') {

                var targetURL = '<c:url value="NewBankWizard/Step1.jsp"/>';
                var title = 'New Bank Registration';
                launchDHXWindow(570, 440, targetURL, 0, title);
            }
        }

        function displayAgentFarmers(agroDealerId){

            var qString = "<c:url value="../dealerFarmersGridData.jsp"/>?agroDealerId="+agroDealerId;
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

            var qString = "<c:url value="../locationServiceProvidersGridData.jsp"/>?locationId="+locationId;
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


        function updateDealerBusinessLink(recipientId, columnId,state){
            moduleProgressOn();
            var url = "<c:url value="../actions/actionUpdateDealerBusinessLink.jsp"/>?agroDealerId=${param.agroDealerId}&recipientId="+recipientId+"&state="+state;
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
                            reloadMe(${param.agroDealerId});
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
                var submitUrl = "<c:url value="../actions/actionCreateRetailOutlet.jsp"/>?agroDealerId=${param.agroDealerId}";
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
                    var submitUrl = "<c:url value="../actions/actionUpdateAgroDealerAttribute.jsp"/>?agroDealerId=${param.agroDealerId}&fieldName="+fieldName+"&fieldValue=" + fieldValue;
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
<body onload="doOnLoad();" style="cursor:default;" marginwidth="0" marginheight="0">
<br>
<div id="fspPagingArea"></div>
<div id="fspRecInfoArea"></div>

</body>
