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
    <script type="text/javascript" language="javascript"
            src="<c:url value="/javascript/dhtml-form-scripts.js"/>"></script>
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
    <script type="text/javascript"
            src="<c:url value="/dhtmlx/datagrid/codebase/excells/dhtmlxgrid_excell_combo.js"/>"></script>
    <script type="text/javascript"
            src="<c:url value="/dhtmlx/datagrid/codebase/excells/dhtmlxgrid_excell_grid.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_start.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxcommon.js"/>"></script>
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">
    <script type="text/javascript">

        var dhxTabbar, applicationLayout, dhxToolbar, dhtmlxWin, dhxWins, dhxOrganizationsDataGridView, dhxLayout;
        var satelliteRecordsPerPage = 200;
        var satellitePagesToDisplay = 10;

        var branchRecordsPerPage = 200;
        var branchPagesToDisplay = 10;
        var createLinkageCheckboxColumn = 7;
        var selectedOrganizations = 0;

        function doOnLoad() {
            applicationLayout = new dhtmlXLayoutObject(document.body, '2E');
            setupGridToolbar();
            setupOrganizationsGrid(${param.agroDealerId});
            setupAgentLinkagesDendogram(${param.agroDealerId});
        }

        function setupAgentLinkagesDendogram() {
            dhxLayout = applicationLayout.cells("b").attachLayout("1C");
            var graphUrl = "<c:url value="dealerBusinessLinkagesDendogram.jsp?agroDealerId=${param.agroDealerId}"/>";
            dhxLayout.setSkin("dhx_skyblue");
            dhxLayout.cells("a").showHeader();
            dhxLayout.cells("a").setText("${agroDealer.organizationName} Business Linkage Graph");
            dhxLayout.cells("a").attachURL(graphUrl);

        }

        function setupOrganizationsGrid(agroDealerId) {
            var qString = "<c:url value="dealerPartnersGridData.jsp"/>?agroDealerId=" + agroDealerId;
            if (dhxOrganizationsDataGridView) {
                //do nothing
                dhxOrganizationsDataGridView.clearAll();
            } else {
                applicationLayout.cells("a").hideHeader();
                applicationLayout.cells("a").setHeight(200);
                //attach a grid to the layout
                dhxOrganizationsDataGridView = applicationLayout.cells("a").attachGrid();
                dhxOrganizationsDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
                dhxOrganizationsDataGridView.setSkin("dhx_skyblue");
                dhxOrganizationsDataGridView.setHeader("#,&nbsp;,Organization,Type,Linkages, Contracts, Registered On,Link Now");
                dhxOrganizationsDataGridView.setColSorting("int,na,str,str,str,str,date,str");
                dhxOrganizationsDataGridView.setInitWidths("45,20,200,100,70,70,120,*");
                dhxOrganizationsDataGridView.setColAlign("right,left,left,left,center,center,left,center");
                dhxOrganizationsDataGridView.setColTypes("ro,img,ro,ro,ro,ro,ro,ch");
                dhxOrganizationsDataGridView.init();
                dhxOrganizationsDataGridView.attachEvent("onCheck", updateDealerBusinessLink);
                dhxOrganizationsDataGridView.attachEvent("onXLS", dataLoadingStarted);
                dhxOrganizationsDataGridView.attachEvent("onXLE", dataLoadingEnded);
            }
            if (agroDealerId != 0) {
                dhxOrganizationsDataGridView.loadXML(qString);
                dhxOrganizationsDataGridView.groupBy(3);// the grid is grouped by the 4th column
                dhxOrganizationsDataGridView.collapseAllGroups();

            }
        }

        function dataLoadingEnded(grid_obj) {
            if (dhxOrganizationsDataGridView.getRowsNum() > 0) {
                //dhxOrganizationsDataGridView.setColLabel(createLinkageCheckboxColumn, "<img src='<c:url value="/dhtmlx/datagrid/codebase/imgs/item_chk0.gif" />'> Select All");
            }
            moduleProgressOff();
        }

        function setupGridToolbar() {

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
            if (buttonId == 'btnRefresh') {
                setupOrganizationsGrid(${param.agroDealerId})
            }
        }

        function displayAgentFarmers(agroDealerId) {

            var qString = "<c:url value="../dealerFarmersGridData.jsp"/>?agroDealerId=" + agroDealerId;
            if (dhxSatelliteDataGridView) {
                //do nothing
                dhxSatelliteDataGridView.clearAll();
            } else {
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
            if (agroDealerId != 0) {
                dhxSatelliteDataGridView.loadXML(qString);
            }
        }


        function refreshParentGrid() {
            displayLocationFSPGrid(${param.locationId})
        }

        function displayLocationFSPGrid(locationId) {

            var qString = "<c:url value="../locationServiceProvidersGridData.jsp"/>?locationId=" + locationId;
            if (dhxOrganizationsDataGridView) {
                //do nothing
                dhxOrganizationsDataGridView.clearAll();
            } else {
                dhxOrganizationsDataGridView = new dhtmlXGridObject('fspGrid');
                dhxOrganizationsDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
                dhxOrganizationsDataGridView.setSkin("dhx_skyblue");
                dhxOrganizationsDataGridView.setHeader("<b>Location Service Providers</b>,#cspan,#cspan,#cspan,#cspan");
                dhxOrganizationsDataGridView.attachHeader("#,&nbsp;,Provider,Branch Name,Service");
                dhxOrganizationsDataGridView.setInitWidths("45,20,100,110,120");
                dhxOrganizationsDataGridView.setColTypes("ro,img,ro,ro,ro");
                dhxOrganizationsDataGridView.setColSorting("int,na,str,str,str");
                dhxOrganizationsDataGridView.setColAlign("right,left,left,left,left");
                dhxOrganizationsDataGridView.enablePaging(true, branchRecordsPerPage, branchPagesToDisplay, "fspPagingArea", true, "fspRecInfoArea");
                dhxOrganizationsDataGridView.setPagingSkin("bricks");
                dhxOrganizationsDataGridView.init();
                dhxOrganizationsDataGridView.attachEvent("onRowDblClicked", displayLocationEditor);
                dhxOrganizationsDataGridView.attachEvent("onRowSelect", displayLocationSatellites);
                dhxOrganizationsDataGridView.attachEvent("onXLS", dataLoadingStarted);
                dhxOrganizationsDataGridView.attachEvent("onXLE", dataLoadingEnded);
            }
            if (locationId != 0) {
                dhxOrganizationsDataGridView.loadXML(qString);
            }
        }


        function updateDealerBusinessLink(recipientId, columnId, state) {

            var url = "<c:url value="../actions/actionUpdateDealerBusinessLink.jsp"/>?agroDealerId=${param.agroDealerId}&recipientId=" + recipientId + "&state=" + state;
            var ajaxRequest = GetBrowserXMLHttpRequest();
            moduleProgressOn();
            // Create a function that will receive data sent from the server
            ajaxRequest.onreadystatechange = function () {
                if (ajaxRequest.readyState == 4) {
                    var response = ajaxRequest.responseText;
                    response = response.trimAll();
                    var resultList = response.split('|');
                    if (resultList.length > 1) {
                        var code = resultList[0];
                        if (code == 0) {
                            //update successful, refresh satellite grid
                            moduleProgressOff();
                            reloadMe(${param.agroDealerId});
                        } else {
                            //not successful with update, notify user
                        }
                    }
                }
            };
            ajaxRequest.open("GET", url, true);
            ajaxRequest.send(null);
        }


        function clearSatelliteCheckBoxes(state) {
            dhxSatelliteDataGridView.forEachRow(function (id) {
                var cell = dhxSatelliteDataGridView.cells(id, 5);
                if (cell.isCheckbox()) {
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
        function doOnSatelliteCheck(rowID, cInd, state) {

        }

        function closeWindow() {
            dhtmlxWin.close();
        }

        function createNewLocation(agroDealerId) {
            if (agroDealerId > 0) {
                //save this field
                var submitUrl = "<c:url value="../actions/actionCreateRetailOutlet.jsp"/>?agroDealerId=${param.agroDealerId}";
                var ajaxRequest = GetBrowserXMLHttpRequest();
                // Create a function that will receive data sent from the server
                ajaxRequest.onreadystatechange = function () {
                    if (ajaxRequest.readyState === 4) {
                        moduleProgressOff();
                        var response = ajaxRequest.responseText;
                        response = response.trimAll();
                        var resultList = response.split('|');
                        if (resultList.length > 1) {
                            var code = resultList[0];
                            var newValue = resultList[1];
                            if (code === 0) {
                                //update successful, refresh satellite grid
                                reloadMe(agroDealerId);
                            } else {
                                //not successful with update, notify user
                            }
                        }

                    }
                };
                ajaxRequest.open("GET", submitUrl, true);
                ajaxRequest.send(null);
                moduleProgressOn();

            } else {
                alert("Enter a value for this field.");
            }
        }

        function reloadMe(agroDealerId) {
            parent.displayDealerDetails(agroDealerId);
        }

        function saveFieldValue(field) {
            var fieldValue = field.value;
            var fieldName = field.id;
            if (fieldValue.length > 0) {
                disableFieldEditing(field);
                if (ifFieldValueChanged(field, "tempField")) {
                    //moduleProgressOn();
                    //save this field
                    var submitUrl = "<c:url value="../actions/actionUpdateAgroDealerAttribute.jsp"/>?agroDealerId=${param.agroDealerId}&fieldName=" + fieldName + "&fieldValue=" + fieldValue;
                    var ajaxRequest = GetBrowserXMLHttpRequest();
                    // Create a function that will receive data sent from the server
                    ajaxRequest.onreadystatechange = function () {
                        if (ajaxRequest.readyState === 4) {
                            var response = ajaxRequest.responseText;
                            response = response.trimAll();
                            var resultList = response.split('|');
                            if (resultList.length > 1) {
                                var code = resultList[0];
                                var newValue = resultList[1];
                                if (code === 0) {
                                    //update successful, refresh satellite grid
                                    field.style.display = "none";
                                    updateHtmlField(field, newValue, "Html");
                                    //moduleProgressOff();
                                } else {
                                    //not successful with update, notify user
                                }
                            }
                        }
                    };
                    ajaxRequest.open("GET", submitUrl, true);
                    ajaxRequest.send(null);
                } else {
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
<div id="fspRecInfoArea"></div>

</body>
