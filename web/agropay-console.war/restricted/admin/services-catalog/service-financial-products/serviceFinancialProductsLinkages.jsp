<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.views.Contract" %>
<%@ page import="com.ads.agropay.persistence.views.Organization" %>
<%@ page import="com.ads.agropay.persistence.views.Service" %>
<%@ page import="com.ads.agropay.persistence.views.enums.ServicesType" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.List" %>
<%@ page contentType="text/html" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<%
    Long serviceId = Long.valueOf(request.getParameter("serviceId"));
    Service service = ConsoleApplicationCore.getInstance().getAgroServicesResource().getById(serviceId).getPayload();
    List<Long> clients = new ArrayList<Long>();
    if (service.getServicesType() == ServicesType.AGENCY) {
        //then this organizations may have contracts running on this service
        List<Contract> serviceContracts = ConsoleApplicationCore.getInstance().getContractResource().getAllServiceContracts(service.getAgroServiceId()).getPayload().getValues();
        for (Contract serviceContract : serviceContracts) {
            System.out.println("serviceContract.toXML() ===>" + serviceContract.toXML());
            clients.add(serviceContract.getClient().getOrganizationId());
        }
        pageContext.setAttribute("clients", clients.toString());
    } else {

    }
    Organization organization = service.getServiceProvider();
    pageContext.setAttribute("service", service);
    session.setAttribute(Service.class.getName(), service);
    pageContext.setAttribute("agency", ServicesType.AGENCY);
    pageContext.setAttribute("widgetWidth", 100);
    pageContext.setAttribute("organization", organization);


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

        var recordsPerPage = 20;
        var pagesToDisplay = 10;
        var createLinkageCheckboxColumn = 7;
        var selectedOrganizations = 0;
        var graphUrl = "<c:url value="financialProductLinkagesDendogram.jsp?serviceId=${param.serviceId}"/>";

        function doOnLoad() {
            applicationLayout = new dhtmlXLayoutObject(document.body, '2E');
            setupGridToolbar();

            <c:if test="${service.servicesType==agency}">
            setupAgentServicesGrid();
            setupFinancialProductLinkagesDendogram();
            </c:if>
            <c:if test="${service.servicesType!=agency}">
            setupFinancialProductsGrid();
            setupFinancialProductLinkagesDendogram();
            </c:if>


        }

        function setupFinancialProductLinkagesDendogram() {
            dhxLayout = applicationLayout.cells("b").attachLayout("1C");
            dhxLayout.setSkin("dhx_skyblue");
            dhxLayout.cells("a").showHeader();
            dhxLayout.cells("a").setText("${service.serviceName} Commodity Association Graph");
            dhxLayout.cells("a").attachURL(graphUrl);

        }

        function setupFinancialProductsGrid() {

            var qString = "<c:url value="financialProductCatalogGridData.jsp"/>?servicesType=${param.servicesType}&clients=${clients}&serviceProvider=${organization.organizationId}";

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
                dhxOrganizationsDataGridView.setHeader("&nbsp;,Product Name,Short Name,Provider,Type,Interest,Amortization,Repayments,Frequency");
                dhxOrganizationsDataGridView.setColTypes("img,ro,ro,ro,ro,ro,ro,ro,ro");
                dhxOrganizationsDataGridView.setInitWidths("20,210,75,150,90,60,120,100,100");
                dhxOrganizationsDataGridView.setColAlign("left,left,left,left,left,center,left,center,left");
                dhxOrganizationsDataGridView.setColSorting("str");
                dhxOrganizationsDataGridView.enablePaging(true, recordsPerPage, pagesToDisplay, "pagingArea", true, "infoArea");
                dhxOrganizationsDataGridView.setPagingSkin("bricks");


                dhxOrganizationsDataGridView.init();
                dhxOrganizationsDataGridView.attachEvent("onCheck", updateFinancialProductLink);
                dhxOrganizationsDataGridView.attachEvent("onXLS", dataLoadingStarted);
                dhxOrganizationsDataGridView.attachEvent("onXLE", dataLoadingEnded);
            }
            dhxOrganizationsDataGridView.loadXML(qString);
        }

        function setupAgentServicesGrid() {

            var qString = "<c:url value="financialProductCatalogGridData.jsp"/>?servicesType=${param.servicesType}&serviceProvider=${organization.organizationId}";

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
                dhxOrganizationsDataGridView.setHeader("&nbsp;,Product Name,Short Name,Provider,Type,Interest,Amortization,Repayments,Frequency");
                dhxOrganizationsDataGridView.setColTypes("img,ro,ro,ro,ro,ro,ro,ro,ro");
                dhxOrganizationsDataGridView.setInitWidths("20,230,75,150,90,60,120,100,*");
                dhxOrganizationsDataGridView.setColAlign("left,left,left,left,left,center,left,center,left");
                dhxOrganizationsDataGridView.setColSorting("str");
                dhxOrganizationsDataGridView.enablePaging(true, recordsPerPage, pagesToDisplay, "pagingArea", true, "infoArea");
                dhxOrganizationsDataGridView.setPagingSkin("bricks");


                dhxOrganizationsDataGridView.init();
                dhxOrganizationsDataGridView.attachEvent("onCheck", updateFinancialProductLink);
                dhxOrganizationsDataGridView.attachEvent("onXLS", dataLoadingStarted);
                dhxOrganizationsDataGridView.attachEvent("onXLE", dataLoadingEnded);
            }
            dhxOrganizationsDataGridView.loadXML(qString);
        }

        function dataLoadingEnded(grid_obj) {
            if (dhxOrganizationsDataGridView.getRowsNum() > 0) {
                //dhxOrganizationsDataGridView.setColLabel(createLinkageCheckboxColumn, "<img src='<c:url value="/dhtmlx/datagrid/codebase/imgs/item_chk0.gif" />'> Select All");
            }
            //dhxOrganizationsDataGridView.groupBy(3);// the grid is grouped by the 4th column
            //dhxOrganizationsDataGridView.collapseAllGroups();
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
                setupFinancialProductsGrid(${param.serviceId});
                dhxLayout.cells("a").attachURL(graphUrl);
            }
        }


        function updateFinancialProductLink(productId, columnId, state) {

            var url = "<c:url value="../actions/actionUpdateFinancialProductInServiceCatalog.jsp"/>?serviceId=${param.serviceId}&productId=" + productId + "&providerId=${organization.organizationId}&state=" + state;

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

                        } else {
                            //not successful with update, notify user
                            alert(resultList[1]);
                        }
                    }
                    moduleProgressOff();
                    setupFinancialProductsGrid();
                    dhxLayout.cells("a").attachURL(graphUrl);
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
        function doOnCheck(rowID, cInd, state) {


        }

        function closeWindow() {
            dhtmlxWin.close();
        }

        function createNewLocation(serviceId) {
            if (serviceId > 0) {
                //save this field
                var submitUrl = "<c:url value="../actions/actionCreateRetailOutlet.jsp"/>?serviceId=${param.serviceId}";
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
                                reloadMe(serviceId);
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

        function saveFieldValue(field) {
            var fieldValue = field.value;
            var fieldName = field.id;
            if (fieldValue.length > 0) {
                disableFieldEditing(field);
                if (ifFieldValueChanged(field, "tempField")) {
                    //moduleProgressOn();
                    //save this field
                    var submitUrl = "<c:url value="../actions/actionUpdateAgroDealerAttribute.jsp"/>?serviceId=${param.serviceId}&fieldName=" + fieldName + "&fieldValue=" + fieldValue;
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
<div id="pagingArea"></div>
<div id="infoArea"></div>

</body>
