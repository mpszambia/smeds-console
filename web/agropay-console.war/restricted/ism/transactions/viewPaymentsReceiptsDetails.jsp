<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.views.ProduceReceipt" %>
<%@ page import="org.joda.time.DateTime" %>
<%@ page import="java.sql.Timestamp" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<%
    SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yy HH:mm:ss");
    String id = request.getParameter("prcnId");
    System.out.println("prcnId = " + id);
    long prcnId = Long.parseLong(id);

    ProduceReceipt produceReceipt = ConsoleApplicationCore.getInstance().getProduceReceiptResource().getPrcnById(prcnId).getPayload();
    String prcnNumber = produceReceipt.getPrcnNumber();
    DateTime receiptDate;
    Timestamp timestamp = produceReceipt.getCreationTime();
    receiptDate = new DateTime(timestamp);


    pageContext.setAttribute("formattedReceiptDate", dateFormat.format(receiptDate.toDate()));
    pageContext.setAttribute("prcnNumber", prcnNumber);
    pageContext.setAttribute("produceReceipt", produceReceipt);

%>

<head>
    <title>No Context</title>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <script language="javascript" src="<c:url value="/javascript/ToolsGlobalInclude.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/ToolBarButtons.js"/>"></script>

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

</head>
<c:url var="iconBase" value="/images"/>
<body style="cursor:default" background="<c:url value="/images/body_white.gif"/>" leftmargin="0" topmargin="0"
      marginwidth="0" marginheight="0">
<table class="infotableborder" width="100%" border="0" cellspacing="0" cellpadding="0">
    <tr>
        <td>
            <table class="infotable" width="100%" border="0" cellspacing="0" cellpadding="2">
                <tr>
                    <td valign="top" width="40"><img src="<c:url value="/images/icons/biginfo.gif"/>" width="30"
                                                     height="22"></td>
                    <td width="100%"><b>Shows static Produce Receipt details.</b></td>
                </tr>
                <tr>
                    <td valign="top" colspan="2">
                        <BR>
                        <ul>
                            <b>PRCN #: ${prcnNumber}</b>
                            <hr/>
                            <li>&nbsp;&nbsp;Receipt Date: ${formattedReceiptDate}</li>
                            <li>&nbsp;&nbsp;Location: ${produceReceipt.issuedFrom.locationName},
                                ${produceReceipt.issuedFrom.town.name}</li>
                            <hr/>
                            <li>&nbsp;&nbsp;Status: ${produceReceipt.prcnStatus}</li>
                            <hr/>
                            <li>&nbsp;&nbsp;Beneficiary Name: ${produceReceipt.issuedTo.firstName}
                                ${produceReceipt.issuedTo.lastName}</li>
                            <li>&nbsp;&nbsp;Beneficiary NRC: ${produceReceipt.issuedTo.NRC}</li>
                            <hr/>
                            <li>&nbsp;&nbsp;Product: ${produceReceipt.product.productName}</li>
                            <li>&nbsp;&nbsp;Qty Received: ${produceReceipt.qtyReceived}</li>
                            <hr/>
                            <li>&nbsp;&nbsp;Qty Inspected: ${produceReceipt.qtyInspected}</li>
                            <li>&nbsp;&nbsp;Inspection Date: ${formattedReceiptDate}</li>
                        </ul>
                    </td>
                </tr>

            </table>
        </td>
    </tr>
</table>
<br>
</body>
<script>
    function setupToolBar(toolbar) {

        toolbar.setIconsPath("<c:url value="/images/icons/" />");
        toolbar.addButton('btnSave', 0, "Save", "button_save.gif", "button_save.gif");
        toolbar.setItemToolTip('btnSave', 'Save new vehicle');
        toolbar.addSeparator("sep", 1);

        toolbar.addButton('btnCancel', 4, "Close", "button_cancel.gif", "button_cancel.gif");
        toolbar.setItemToolTip('btnCancel', 'Close this window');
        toolbar.attachEvent("onClick", onButtonClick);

        hideToolBarItem('btnSave');
        return true;
    }

    function hideToolBarItem(itemId) {
        toolbar.hideItem(itemId);
    }

    function showToolBarItem(itemId) {
        toolbar.showItem(itemId);
    }

    function onButtonClick(buttonId) {
        if (buttonId == 'btnCancel') {
            parent.loadModuleContext();
            clearFormFields();
        } else if (buttonId == 'btnSave') {
            submitForm();
        }
    }

    function submitForm() {
        //parent.moduleProgressOn();//sub_registration.jsp
        //document.registerOFRForm.submit();
    }

    function clearFormFields(){

    }
</script>
