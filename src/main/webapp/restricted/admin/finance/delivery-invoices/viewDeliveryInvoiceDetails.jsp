<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.FileResource" %>
<%@ page import="com.ads.agropay.persistence.views.Invoice" %>
<%@ page import="com.ads.agropay.persistence.views.enums.InvoiceStatus" %>
<%@ page import="com.mps.util.CurrencyFormatter" %>
<%@ page import="java.text.SimpleDateFormat" %>

<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix = "fmt" uri = "http://java.sun.com/jsp/jstl/fmt" %>

<%
    SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yy HH:mm:ss");
    String id = request.getParameter("invoiceId");
    long invoiceId = Long.parseLong(id);
    Invoice invoice = ConsoleApplicationCore.getInstance().getInvoiceResource().getInvoiceById(invoiceId).getPayload();

    session.setAttribute(Invoice.class.getName(),invoice);
    String unit = "";

    String serverUrl = ConsoleApplicationCore.getInstance().getAgroPayPersistenceURL().toString();
    String pdfUrl = serverUrl +FileResource.URI+"/delivery-invoice/pdf/" + invoiceId;
    pageContext.setAttribute("invoice", invoice);
    pageContext.setAttribute("transferValue", CurrencyFormatter.format(invoice.getInvoiceValue(),true));
    pageContext.setAttribute("unit", unit);
    pageContext.setAttribute("pdfUrl", pdfUrl);

    pageContext.setAttribute("GENERATED", InvoiceStatus.GENERATED);
    pageContext.setAttribute("ISSUED", InvoiceStatus.ISSUED);
    pageContext.setAttribute("RECEIVED", InvoiceStatus.RECEIVED);
    pageContext.setAttribute("PENDING_PAYMENT", InvoiceStatus.PENDING_PAYMENT);
    pageContext.setAttribute("INVOICE_PAID", InvoiceStatus.INVOICE_PAID);
    pageContext.setAttribute("VOIDED", InvoiceStatus.VOIDED);



%>

<head>
    <title>No Context</title>
    <title>No Context</title>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlx.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/layout/codebase/skins/dhtmlxlayout_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/windows/codebase/skins/dhtmlxwindows_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/datagrid/codebase/skins/dhtmlxgrid_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn_bricks.css"/>">

    <script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcommon.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlx.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcontainer.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.js"/>"></script>

    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgridcell.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_start.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_group.js"/>"></script>
    <script  type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcontainer.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid_export.js"/>"></script>

    <script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcontainer.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.js"/>"></script>

    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlxWindows/codebase/dhtmlxwindows.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/dhtmlxWindows/codebase/skins/dhtmlxwindows_dhx_skyblue.css"/>">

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
    <script type="text/javascript">

        var dhtmlxWin, dhxWins;
        var myToolbar;
        var dhxDataGridView;
        var displayRows = 25;
        var recordsPerPage = 50;
        var pagesToDisplay = 10;
        var supplierColumn = 6;
        var dataUrl = '<c:url value="sub_list_delivery_invoices_data.jsp"/>';
        var payDeliveriesCheckBox = 1;
        var dropDeliveriesCheckBox = 9;


        function doOnLoad() {
            setupToolBar();
            setupPurchasesGrid();
        }

        function setupPurchasesGrid() {
            if (!dhxDataGridView) {
                dhxDataGridView = new dhtmlXGridObject('gridbox');
                dhxDataGridView.preventIECaching(true);
                dhxDataGridView.setHeader("&nbsp;,Pay,Delivery Note #,Status,Qty,Price,Supplier,GRV#, Delivery Time, Drop");
                dhxDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
                dhxDataGridView.setSkin("dhx_skyblue");
                dhxDataGridView.setColTypes("img,ch,ro,ro,ro,ro,ro,ro,ro,ch");
                dhxDataGridView.setColSorting("na,str,str,str,str,str,str,str,date,str");
                dhxDataGridView.setInitWidths("20,60,120,120,60,100,220,80,120,60");
                dhxDataGridView.setColAlign("left,center,left,left,left,left,left,left,left,center");
                dhxDataGridView.attachEvent("onCheck", rowChecked);
                dhxDataGridView.attachEvent("onXLS", dataLoadingStarted);
                dhxDataGridView.attachEvent("onXLE", dataLoadingEnded);
                dhxDataGridView.init();
            }
            dhxDataGridView.clearAll();
            dhxDataGridView.loadXML(dataUrl);
        }


        function setupToolBar(){

            myToolbar = new dhtmlXToolbarObject({
                parent: "toolbarObj"
            });

            myToolbar.setIconsPath("<c:url value="/images/icons/" />");
            myToolbar.setSkin('dhx_skyblue');

            myToolbar.addButton("btnPrint", 0, "&nbsp;Print", "printer.png", "printer.png");
            myToolbar.setItemToolTip('btnPrint', 'Print delivery note');
            myToolbar.addSeparator("sep1", 1);
            <c:if test="${invoice.invoiceStatus==PENDING_PAYMENT}">
            myToolbar.addButton("btnInvoice", 2, "&nbsp;Invoice Delivery", "delivery_fast-mail_24.png", "delivery_fast-mail_24.png");
            myToolbar.setItemToolTip('btnInvoice', 'Mark VOIDED');
            myToolbar.addSeparator("sep2", 3);
            </c:if>
            <c:if test="${invoice.invoiceStatus==VOIDED}">
            myToolbar.addButton("btnProcessed", 4, "&nbsp;Delivery Paid", "delivery_fast-mail_24.png", "delivery_fast-mail_24.png");
            myToolbar.setItemToolTip('btnProcessed', 'Mark paid');
            myToolbar.addSeparator("sep1", 5);
            </c:if>

            myToolbar.attachEvent("onClick", onButtonClick);

        }


        function rowChecked(rId,cInd,state) {
            if(cInd===payDeliveriesCheckBox){
                payDeliveryNoteTransactions();
            }else if(cInd===dropDeliveriesCheckBox){
                dropDeliveryNoteTransactions();
            }
        }

        function payDeliveryNoteTransactions(){
            alert("payDeliveryNoteTransactions");
        }

        function dropDeliveryNoteTransactions(){
            alert("dropDeliveryNoteTransactions");
        }

        function dataLoadingStarted(grid_obj) {
        }

        function dataLoadingEnded(grid_obj) {
            grid_obj.groupBy(supplierColumn,["","","","","#stat_total","","#title","","",""]);// the grid is grouped by the 4th column, qty
        }



        function onButtonClick(buttonId) {

            switch (buttonId) {

                case 'btnInvoice' :{
                    generateSalesInvoice();
                }
                    break;
                case 'btnProcessed' :{
                    deliveryNotePaid();
                }
                    break;
                case 'btnPrint' :{
                    printDeliveryInvoice(${invoice.invoiceId});
                }
                    break;
                case 'btnExcel' : {
                    exportToExcel();
                }
                    break;

            }
        }

        function printDeliveryInvoice(invoiceId) {
            //alert("Print delivery note ["+invoiceId+"]");
            var dhxWindow = new dhtmlXWindows();
            var targetUrl = '${pdfUrl}';
            var title = 'Print Delivery Invoice';

            var width = screen.availWidth * 0.5;
            var height = screen.availHeight * 0.5;

            var dhxWin = dhxWindow.createWindow("newWindow", 100, 20, width, height);
            dhxWin.setText(title);
            dhxWin.button("close").show();
            dhxWin.button("park").hide();
            dhxWin.denyResize();
            dhxWin.attachURL(targetUrl);
        }


        function exportToExcel() {
            if(dhxDataGridView) {
                dhxDataGridView.toExcel('/XML2Excel/generate', 'color');
            }
        }

        function generateSalesInvoice(){

            document.getElementById("action").value='${VOIDED}';
        }


        function deliveryNotePaid(){
            document.getElementById("action").value='${INVOICE_PAID}';
            submitForm();
        }

        //1. Update request to AUTHORIZED state
        //2. StockManager then converts into Loading Order
        //3. Loading Order is in a state of PENDING-COLLECTION
        function submitForm() {
            var actionValue = document.getElementById("action").value;
            var url = '<c:url value="actions/actionAdjustDeliveryInvoiceWorkflow.jsp"/>?action='+actionValue;
            var ajaxRequest = GetBrowserXMLHttpRequest();
            // Create a function that will receive data sent from the server
            ajaxRequest.onreadystatechange = function () {
                if (ajaxRequest.readyState === 4) {
                    parent.loadSubOrderGrid();
                }
            };
            ajaxRequest.open("GET", url, true);
            ajaxRequest.send(null);
        }

    </script>
</head>
<c:url var="iconBase" value="/images"/>
<body onload="doOnLoad();" style="cursor:default" background="<c:url value="/images/body_white.gif"/>" leftmargin="0" topmargin="0"
      marginwidth="0" marginheight="0">
<div id="toolbarObj"></div>
<input type="hidden" id="action" name="action" value=""/>
<table class="infotableborder" width="100%" border="0" cellspacing="0" cellpadding="0">
    <tr>
        <td>
            <table class="infotable" width="100%" border="0" cellspacing="0" cellpadding="2">
                <tr>
                    <td valign="top" width="40"><img src="<c:url value="/images/icons/biginfo.gif"/>" width="30"
                                                     height="22"></td>
                    <td width="100%"><b>${invoice.invoiceNumber} details.</b></td>
                </tr>
                <tr>
                    <td valign="top" colspan="2">
                        <BR>
                        <ul>
                            <b>Invoice #: ${invoice.invoiceNumber}</b>
                            <hr/>
                            <li>&nbsp;&nbsp;Date: <fmt:formatDate type = "date"
                                                                  value = "${invoice.creationTime}"/></li>
                            <li>&nbsp;&nbsp;Value: K${transferValue}</li>
                            <li>&nbsp;&nbsp;Status: ${invoice.invoiceStatus.readableValue}</li>
                        </ul>
                    </td>
                </tr>
            </table>
        </td>
    </tr>
</table>
<div id="gridbox" style="width:99%;height:60%;"></div>
<div id="infoArea"></div>
<div id="pagingArea"></div>

</body>
