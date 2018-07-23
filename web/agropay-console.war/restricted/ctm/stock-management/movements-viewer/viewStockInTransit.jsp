<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.BusinessResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="org.joda.time.DateTime" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.util.Date" %>
<%--
 Created by IntelliJ IDEA.
 User: marcus.achiume
 Date: Oct 1, 2012
 Time: 5:10:13 PM
 To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="util" uri="mps-util" %>

<util:noCache/>

<c:set var="dateFormat" value="yyyy-MM-dd"/>
<c:set var="today" value="<%= new Date() %>"/>

<html>
<head>
    <title></title>
    <style type="text/css">
        .tg {
            border-collapse: collapse;
            border-spacing: 0;
            border-color: #ccc;
        }

        .tg th {
            font-family: Tahoma, serif;
            font-size: 11px;
            padding: 2px 5px;
            overflow: hidden;
            word-break: normal;
            border: 1px solid #ccc;
            font-weight: bold;
            color: #333;
            background-color: #f0f0f0;
        }

        .tg td {
            font-family: Tahoma, serif;
            font-size: 11px;
            padding: 2px 5px;
            overflow: hidden;
            word-break: normal;
            border: 1px solid #ccc;
            color: #333;
            background-color: #fff;
        }

        .tg .tg-yw4l {
            vertical-align: top
        }

        .even {
            background-color: #E6E6FA;
        }

        .uneven {
            background-color: #F0F8FF;
        }
    </style>
    <link rel="stylesheet" type="text/css" href="<c:url value="/css/applicationStyle.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout_full.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlx.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/layout/codebase/skins/dhtmlxlayout_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/windows/codebase/skins/dhtmlxwindows_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlxTabbar/codebase/dhtmlxtabbar.css"/>">

    <script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlx.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout_full.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>

    <script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcontainer.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlxTabbar/codebase/dhtmlxtabbar.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlxTabbar/codebase/dhtmlxtabbar_start.js"/>"></script>

    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/scripts.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/datagrid/codebase/skins/dhtmlxgrid_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn_bricks.css"/>">

    <script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgridcell.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_start.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/String.prototype.currencyFormat.js"/>"></script>

    <%
        SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yy HH:mm:ss");
        User currentUser = (User) session.getAttribute(User.SessionAttributeName);
        String contextPath = ConsoleApplicationCore.getInstance().getAgroPayPersistenceURL().toString();
        String createUrl = contextPath + BusinessResource.URI + "/bank-confirmation-list/create/form";
        pageContext.setAttribute("createUrl", createUrl);
        pageContext.setAttribute("currentUser", currentUser);
        DateTime now = new DateTime();
        pageContext.setAttribute("creationTime", dateFormat.format(now.toDate()));
        pageContext.setAttribute("widgetWidth", 75);
    %>

    <script type="text/javascript">

        var bgWarningColor = 'yellow';
        var bgOkayColor = '';
        var bgSuccessColor = 'green';
        var bgErrorColor = 'red';
        var dhxMovementDataGridView;
        var searchValue;
        var movementRecordsPerPage = 20;
        var movementPagesToDisplay = 20;
        var productColumn = 4;
        var selectedPRCNs = 0;
        var prcnMasterCheckBoxState = false;

        function setupToolBar(toolbar) {

            toolbar.setIconsPath("<c:url value="/images/icons/" />");
            toolbar.addButton('btnRefresh', 0, "Refresh", "refresh.png", "refresh.png");
            toolbar.setItemToolTip('btnRefresh', 'Refresh the inbox');
            toolbar.addSeparator("sep", 1);
            toolbar.addButton('btnClose', 2, "Close", "button_close.gif", "button_cancel.gif");
            toolbar.setItemToolTip('btnClose', 'Close');
            toolbar.addSeparator("sep", 3);
            toolbar.attachEvent("onClick", onButtonClick);

        }

        function onButtonClick(buttonId) {
            if (buttonId == 'btnClose') {
                noContext();
            } else if (buttonId == 'btnRefresh') {
                setupGeneratedStockMovementsGrid(true);
            }
        }


        /**
         * Clears the disbursing banks table if it has any values in it
         */
        function clearStockViewTables() {
            var destinationStockViewTable = document.getElementById("destinationStockViewTable");
            var rowCount = destinationStockViewTable.rows.length;
            while (--rowCount) {
                destinationStockViewTable.deleteRow(rowCount);
            }

            var originStockViewTable = document.getElementById("originStockViewTable");
            rowCount = originStockViewTable.rows.length;
            while (--rowCount) {
                originStockViewTable.deleteRow(rowCount);
            }
        }

        function updateStockViewTable(tableName, organizationName, locationName, productName, qty, inTransit) {
            var destinationStockViewTable = document.getElementById(tableName);
            var tableReference = destinationStockViewTable.getElementsByTagName('tbody')[0];
            // Insert a row in the table in the 1st row
            var newRow = tableReference.insertRow(1);
            // Insert the cells in the row
            var organizationNameCell = newRow.insertCell(0);
            var locationNameCell = newRow.insertCell(1);
            var productNameCell = newRow.insertCell(2);
            var qtyCell = newRow.insertCell(3);
            var inTransitCell = newRow.insertCell(4);

            organizationNameCell.setAttribute("class", "tg-yw4l");
            locationNameCell.setAttribute("class", "tg-yw4l");
            productNameCell.setAttribute("class", "tg-yw4l");
            qtyCell.setAttribute("class", "tg-yw4l");
            inTransitCell.setAttribute("class", "tg-yw4l");

            //set values
            organizationNameCell.innerHTML = organizationName;
            locationNameCell.innerHTML = locationName;
            productNameCell.innerHTML = productName;
            qtyCell.innerHTML = qty;
            inTransitCell.innerHTML = inTransit;
        }


        function noContext() {

        }

        function moduleProgressOn() {
            //parent is sub_confirmations.jsp
            parent.moduleProgressOn();
        }

        function moduleProgressOff() {
            //parent is sub_confirmations.jsp
            parent.moduleProgressOff();
        }

        function clearStockMovementSummaryValues() {
            var produceReceiptsField = document.getElementById("produceReceipts");
            produceReceiptsField.value = "";
            var bclTotalValueField = document.getElementById("bclTotalValue");
            var prcnTotalCountValueField = document.getElementById("prcnTotalCountValue");
            bclTotalValueField.value = 0;
            prcnTotalCountValueField.value = 0;
            var bclValueHtmlField = document.getElementById("bclValue");
            var prcnCountHtmlField = document.getElementById("prcnCount");
            bclValueHtmlField.innerHTML = "K0.00";
            prcnCountHtmlField.innerHTML = "0";
            selectedPRCNs = 0;
            /*toolbar.disableItem('btnAction');*/
        }


        function setupGeneratedStockMovementsGrid(refresh) {
            searchValue = "${param.searchValue}";
            var qString = "<c:url value="retrieve_stock_in_transit_data.jsp"/>";
            if (!refresh) {
                dhxMovementDataGridView = new dhtmlXGridObject('stockMovementsGrid');
                dhxMovementDataGridView.setHeader("#,&nbsp;,Reference#,Origin Organization,Source Location, Destination Location,Commodity,Qty,Approvals,Status,Date");
                dhxMovementDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
                dhxMovementDataGridView.setSkin("dhx_skyblue");
                dhxMovementDataGridView.setColTypes("ro,img,ro,ro,ro,ro,ro,ro,ro,ro,ro");
                dhxMovementDataGridView.setColSorting("int,na,str,str,str,str,str,str,str,str,str");
                dhxMovementDataGridView.setInitWidths("45,20,140,200,200,200,120,100,180,120,100");
                dhxMovementDataGridView.setColAlign("right,left,left,left,left,left,left,left,left,left,left,left");
                dhxMovementDataGridView.enablePaging(true, movementRecordsPerPage, movementPagesToDisplay, "stockMovementsPagingArea", true, "stockMovementsRecInfoArea");
                dhxMovementDataGridView.setPagingSkin("bricks");
                dhxMovementDataGridView.init();
                dhxMovementDataGridView.enableAlterCss("even", "uneven");
                dhxMovementDataGridView.attachEvent("onRowSelect", doOnStockMovementSelection);
                dhxMovementDataGridView.attachEvent("onXLS", dataLoadingStarted);
                dhxMovementDataGridView.attachEvent("onXLE", dataLoadingEnded);
                dhxMovementDataGridView.loadXML(qString);
            } else {
                dhxMovementDataGridView.loadXML(qString);
            }

        }


        function dataLoadingStarted(grid_obj) {
            //parent is sub_confirmations.jsp
            moduleProgressOn();
        }

        function dataLoadingEnded(grid_obj) {
            //parent is sub_confirmations.jsp
            moduleProgressOff();
        }

        function displayLocationStockDetails(tableName, movementRecordId, type) {
            var name = dhxMovementDataGridView.cells(movementRecordId, productColumn).getValue();
            moduleProgressOn();
            var url = "<c:url value="retrieve_location_stock_data.jsp"/>?type=" + type + "&stockMovementId=" + movementRecordId + "&productName=" + name;
            var ajaxRequest = GetBrowserXMLHttpRequest();
            var stocks, stock, entryList, organizationName, locationName, productName, qty, inTransit;
            // Create a function that will receive data sent from the server
            ajaxRequest.onreadystatechange = function () {
                if (ajaxRequest.readyState == 4) {
                    var response = ajaxRequest.responseText;
                    response = response.trimAll();
                    var resultList = response.split('|');
                    if (resultList.length > 1) {
                        var code = resultList[0];
                        if (code == 0) {
                            //update successful, update table
                            stocks = resultList[1].split(';');
                            for (var i = 0; i < stocks.length; i++) {
                                stock = stocks[i];
                                //each entry is a name@id combination, so that needs splitting
                                entryList = stock.split('@');
                                if (entryList.length > 1) {
                                    organizationName = entryList[0];
                                    locationName = entryList[1];
                                    productName = entryList[2];
                                    qty = entryList[3];
                                    inTransit = entryList[4];
                                    updateStockViewTable(tableName, organizationName, locationName, productName, qty, inTransit);
                                }
                            }
                            moduleProgressOff();
                        } else {
                            //not successful with update, notify user
                        }
                    }
                }
            };
            ajaxRequest.open("GET", url, true);
            ajaxRequest.send(null);
        }

        /**
         *
         * @param movementRecordId
         */
        function doOnStockMovementSelection(movementRecordId) {
            //clear everything in the table
            clearStockViewTables();
            //clearStockMovementSummaryValues();
            displayLocationStockDetails("destinationStockViewTable", movementRecordId, "DESTINATION");
            displayLocationStockDetails("originStockViewTable", movementRecordId, "ORIGIN");
        }

    </script>
</head>

<body bgcolor="#FFFFFF" text="#000000" leftmargin="0" topmargin="0" marginwidth="0"
      marginheight="0">
<form action="${createUrl}" method="post" name="form1" id="form1">
    <input type="hidden" name="createdBy" id="createdBy" value="${currentUser.userId}"/>
    <input type="hidden" name="regionalOfficeId" id="regionalOfficeId" value="-1"/>
    <input type="hidden" name="disbursementBranchId" id="disbursementBranchId" value="-1"/>
    <input type="hidden" name="produceReceipts" id="produceReceipts" value=""/>
    <input type="hidden" name="bclTotalValue" id="bclTotalValue" value="0"/>
    <input type="hidden" name="prcnTotalCountValue" id="prcnTotalCountValue" value="0"/>
    <%--Setup toolbar container--%>
    <div id="toolBarObj"></div>
    <%-- End toolbar container--%>
    <%--start the worksheet area for this BCL--%>
    <table class="controlbox" width="${widgetWidth}%">
        <tr valign="top">
            <td width="50%">
                <fieldset>
                    <legend>New Bank Confirmation List Details :</legend>
                    <table class="fieldbox" width="75%" cellspacing="4" id="editableForm">
                        <tr valign="top">
                            <td style="color:#55ac1b; border-right: 1px #9CBEE7 solid;">
                                <table>
                                    <tr>
                                        <b>Origin Stock Snapshot:</b>
                                    </tr>
                                    <tr>
                                        <td width="left">
                                            <table class="tg" id="originStockViewTable">
                                                <tr>
                                                    <th class="tg-yw4l">Organization</th>
                                                    <th class="tg-yw4l">Location</th>
                                                    <th class="tg-yw4l">Product</th>
                                                    <th class="tg-yw4l">Available Stock</th>
                                                    <th class="tg-yw4l">In-Coming</th>
                                                </tr>
                                                <tr style="height: 10px;">
                                                    <td colspan="5"></td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                            <td style="color:#d40000; ">
                                <table>
                                    <tr>
                                        <b>Destination Stock Snapshot:</b>
                                    </tr>
                                    <tr>
                                        <td width="left">
                                            <table class="tg" id="destinationStockViewTable">

                                                <tr>
                                                    <th class="tg-yw4l">Organization</th>
                                                    <th class="tg-yw4l">Location</th>
                                                    <th class="tg-yw4l">Product</th>
                                                    <th class="tg-yw4l">Available Stock</th>
                                                    <th class="tg-yw4l">In-Transit</th>
                                                </tr>
                                                <tr style="height: 10px;">
                                                    <td colspan="5"></td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                    </table>
                </fieldset>
            </td>
        </tr>
    </table>
    <%--End the worksheet area for this bcl--%>
    <div id="stockMovementsGrid" style="width:${widgetWidth}%;height:60%;background-color:white;"></div>
    <div id="stockMovementsRecInfoArea"></div>
    <div id="stockMovementsPagingArea"></div>
</form>
</body>
<script type="text/javascript">

    var toolbar = new dhtmlXToolbarObject("toolBarObj");
    setupToolBar(toolbar);
    setupGeneratedStockMovementsGrid(false);

</script>
</html>