<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.views.Contract" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.List" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions"
           prefix="fn" %>

<%
    Long contractId = Long.valueOf(request.getParameter("contractId"));
    Contract contract = ConsoleApplicationCore.getInstance().getContractResource().getById(contractId).getPayload();
    session.setAttribute(Contract.class.getName(), contract);
    pageContext.setAttribute("contract", contract);
    List<Contract> syndicates = contract.getSyndicateContracts();
    List<Contract> activeSyndicates = new ArrayList<Contract>();
    if(syndicates!=null && syndicates.size()>0){
        for (Contract syndicate : syndicates) {
            if(syndicate.isActive()) {
                activeSyndicates.add(syndicate);
            }
        }
    }
    pageContext.setAttribute("syndicates", activeSyndicates);
%>

<html>
<head>
    <title>RDA</title>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <style type="text/css">
        .tg  {border-collapse:collapse;border-spacing:0;border-color:#ccc;}
        .tg th{ font-family: Tahoma, serif;font-size:11px;padding:2px 5px;overflow:hidden;word-break:normal;
            border: 1px solid #ccc; font-weight:bold;
            color:#333;background-color:#f0f0f0;}
        .tg td{ font-family: Tahoma, serif;font-size:11px;padding:2px 5px;overflow:hidden;word-break:normal;
            border: 1px solid #ccc;
            color:#333;background-color:#fff;}
        .tg .tg-yw4l{vertical-align:top}

        .even{
            background-color:#E6E6FA;
        }
        .uneven{
            background-color:#F0F8FF;
        }
        BODY {
            border: 0;
            margin: 0;
            cursor: default;
        }

        .cashClassification {
            font-family: Tahoma;
            font-weight: bold;
        }

        .valueField {
            font-family: Tahoma;
            font-weight: normal;
        }

        .cashClassification_consolidation {
            font-family: Tahoma;
            font-weight: bold;
            color: #009999;
        }

        .cashClassification_summary {
            font-family: Tahoma;
            font-weight: bold;
            color: #006666;
        }

        .header {
            font-family: Tahoma;
            font-weight: bolder;
        }

        .actual {
            font-family: Tahoma;
            font-weight: bold;
        }

        DIV {
            font-family: Tahoma;
            font-weight: bold;
        }

        .warning {
            /*visibility:hidden;*/
            display: none;
            font-family: Tahoma;
            font-weight: bold; /*color:red;           */
        }

        HR {
            width: 100%; /*font-size:smaller;*/
            color: green;
            vertical-align: bottom;
        }

        .specialTD {
            border-bottom-color: green;
            border-bottom-style: dashed;
            border-bottom-width: 1px;

        }
    </style>

    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/datagrid/codebase/skins/dhtmlxgrid_dhx_skyblue.css"/>">

    <script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.js"/>"></script>
    <script src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxcommon.js"/>"></script>
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">

    <script src="<c:url value="/dhtmlx/codebase/dhtmlxcontainer.js"/>"></script>

    <script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/WindowTracking.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/scripts.js"/>"></script>
    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/scripts.js"/>"></script>
    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/XmlParser.js"/>"></script>
    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/util.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/submission.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/gen_Validatorv31.js" />"></script>
    <link rel="stylesheet" type="text/css" href="<c:url value="/css/style.css"/>"/>
    <script type="text/javascript" language="JavaScript">

        var launchWinDhxWins, launchWinDhtmlxWin;
        var dhxDataGridView;
        var checkBoxColumn = 5;

        function setupToolBar(toolbar) {
            toolbar.setIconsPath("<c:url value="/images/icons/" />");
            toolbar.setSkin('dhx_skyblue');
            if(${contract.active}) {
                toolbar.addButton('btnSuspend', 1, "Suspend", "lock.png", null);
                toolbar.setItemToolTip('btnSuspend', 'Suspend contract');
            }else{
                toolbar.addButton('btnActivate', 1, "Activate", "button_refresh.gif", null);
                toolbar.setItemToolTip('btnActivate', 'Activate contract');
            }

            toolbar.addSeparator("sep", 2);
            toolbar.addButton('btnDuplicate', 3, "Duplicate", "button_copy.gif", null);
            toolbar.setItemToolTip('btnDuplicate', 'Duplicate this contract');
            toolbar.addSeparator("sep2", 4);
            toolbar.attachEvent("onClick", onButtonClick);

            return true;
        }

        function onButtonClick(buttonId) {
            if (buttonId === 'btnSuspend' || buttonId === 'btnActivate') {
                toggleContractActiveState();
            }
            else if (buttonId === 'btnDuplicate') {
                duplicateContract();
            }
            else if (buttonId === 'btnCancel') {
                parent.closeWindow();
            }
        }

        function duplicateContract(){
            // Open the contract registration form with contract data pre-populated
            var contractId = ${contract.contractId};
            var url = "<c:url value="../registerNewContractForm.jsp"/>?duplicate=true&contractId=" + contractId;
            parent.displayNewContractForm(url);
        }

        function toggleContractActiveState(){

            var url = "<c:url value="../actions/actionUpdateContractActiveState.jsp"/>";
            var ajaxRequest = GetBrowserXMLHttpRequest();
            parent.moduleProgressOn();
            // Create a function that will receive data sent from the server
            ajaxRequest.onreadystatechange = function() {
                if (ajaxRequest.readyState === 4) {
                    var response = ajaxRequest.responseText;
                    response = response.trim();
                    var resultList = response.split('|');
                    if (resultList.length > 1) {
                        var code = resultList[0];
                        if (code === '0') {
                            //update successful, refresh satellite grid

                        }else{
                            //not successful with update, notify user
                        }
                    }
                    parent.moduleProgressOff();
                    parent.reload();
                }
            };
            ajaxRequest.open("GET", url, true);
            ajaxRequest.send(null);
        }

        function reloadParent(){
            parent.reload();
        }



        function dataLoadingEnded(){
            <c:forEach items="${syndicates}" var="syndicatedContract">
            updateContractSyndicateTable('${syndicatedContract.contractNumber}',
                    '${syndicatedContract.contractType.readableValue}',
                    '${syndicatedContract.contractor.organizationCode}',
                    '<fmt:formatDate value="${syndicatedContract.effectiveDate}" />');
            </c:forEach>
        }

        function clearSatelliteCheckBoxes(state){
            dhxDataGridView.forEachRow(function(id){
                var cell = dhxDataGridView.cells(id,checkBoxColumn);
                if (cell.isCheckbox()){
                    cell.setValue(state);
                }
            });
        }

        function reloadMe(){
            parent.displayCurrentContractForm(${param.contractId});
        }
    </script>


</head>
<body>
<div id="divControlForm" style="position:absolute; width:100%; height:100%; overflow:auto; visibility:visible;">
    <form action="#" name="viewOFRForm" id="viewOFRForm" class="mpsform">
        <c:set var="dateFormat" value="dd MMM yyyy HH:mm"/>
        <%--place toolbar here--%>
        <div id="toolBarObj"></div>
        <%--end toolbar--%>
        <%--start form here--%>
        <fieldset style="width:90%;margin-left:8pt;">
            <legend>Contract Details</legend>
            <table id="controlDetailsTable" style="width: 100%;">
                <tr>
                    <td valign="top">

                        <hr width="100%" size="1" style="color:green;" align="center">
                        <table>
                            <tr>
                                <td align="right">
                                    <label><font size="1" face="Tahoma"><b>Contract Number</b>:</font></label>
                                </td>
                                <td align="left">
                                    <label><font size="1" face="Tahoma">${contract.contractNumber}</font></label>

                                </td>
                            </tr>
                            <tr>
                                <td align="right">
                                    <label><font size="1" face="Tahoma"><b>Contract Description</b>:</font></label>
                                </td>
                                <td align="left">
                                    <label><font size="1" face="Tahoma">${contract.contractDescription}</font></label>
                                </td>
                            </tr>
                            <tr>
                                <td align="right">
                                    <label><font size="1" face="Tahoma"><b>Client</b>:</font></label>
                                </td>
                                <td align="left">
                                    <label><font size="1"
                                                 face="Tahoma">${contract.client.organizationName}</font></label>
                                </td>
                            </tr>
                            <tr>
                                <td align="right">
                                    <label><font size="1" face="Tahoma"><b>Contractor </b>:</font></label>
                                </td>
                                <td align="left">
                                    <label><font size="1" face="Tahoma">${contract.contractor.organizationName}</font></label>
                                </td>
                            </tr>
                            <tr>
                                <td align="right">
                                    <label><font size="1" face="Tahoma"><b>Contract Type</b>:</font></label>
                                </td>
                                <td align="left">
                                    <label><font size="1" face="Tahoma">${contract.contractType.readableValue}</font></label>
                                </td>
                            </tr>
                            <tr>
                                <td align="right">
                                    <label><font size="1" face="Tahoma"><b>Transaction Type</b>:</font></label>
                                </td>
                                <td align="left">
                                    <label><font size="1" face="Tahoma">${contract.transactionType.readableValue}</font></label>
                                </td>
                            </tr>
                            <tr>
                                <td align="right">
                                    <label><font size="1" face="Tahoma"><b>Date of Registration</b>:</font></label>
                                </td>
                                <td align="left">
                                    <label><font size="1" face="Tahoma"><fmt:formatDate
                                            value="${contract.creationTime}"
                                            pattern="${dateFormat}"/></font></label>
                                </td>
                            </tr>
                            <tr>
                                <td align="right">
                                    <label><font size="1" face="Tahoma"><b>Syndicated</b>:</font></label>
                                </td>
                                <td align="left">
                                    <c:choose>
                                        <c:when test="${contract.syndicated}">
                                            <label><font size="1" face="Tahoma">Yes</font></label>
                                        </c:when>
                                        <c:otherwise>
                                            <label><font size="1" face="Tahoma">No</font></label>
                                        </c:otherwise>
                                    </c:choose>
                                </td>
                            </tr>

                        </table>
                    </td>
                    <td valign="top">
                        <hr width="100%" size="1" style="color:green;" align="center">
                        <table>
                            <tr>
                                <td align="right">
                                    <label><font size="1" face="Tahoma"><b>Status</b>:</font></label>
                                </td>
                                <td align="left">
                                    <label><font size="1" face="Tahoma">${contract.contractStatus.readableValue}</font></label>

                                </td>
                            </tr>
                            <tr>
                                <td align="right">
                                    <label><font size="1" face="Tahoma"><b>Service/Product</b>:</font></label>
                                </td>
                                <td align="left">
                                    <label><font size="1" face="Tahoma">${contract.productType.readableValue}</font></label>
                                </td>
                            </tr>
                            <tr>
                                <td align="right">
                                    <label><font size="1" face="Tahoma"><b>Unit of Measure</b>:</font></label>
                                </td>
                                <td align="left">
                                    <label><font size="1" face="Tahoma">${contract.uom.readableValue}</font></label>
                                </td>
                            </tr>
                            <tr>
                                <td align="right">
                                    <label><font size="1" face="Tahoma"><b>Unit Price</b>:</font></label>
                                </td>
                                <td align="left">
                                    <label><font size="1"
                                                 face="Tahoma"><fmt:formatNumber type="currency" currencySymbol="K"
                                                                                 value="${contract.unitPrice}"/></font></label>
                                </td>
                            </tr>
                            <tr>
                                <td align="right">
                                    <label><font size="1" face="Tahoma"><b>Contract Volume</b>:</font></label>
                                </td>
                                <td align="left">
                                    <label><font size="1" face="Tahoma"><fmt:formatNumber groupingUsed="true"
                                                                                          value="${contract.contractVolume}"/> ${contract.uom.readableValue}</font></label>
                                </td>
                            </tr>
                            <tr>
                                <td align="right">
                                    <label><font size="1" face="Tahoma"><b> Delivered Volume</b>:</font></label>
                                </td>
                                <td align="left">
                                    <label><font size="1" face="Tahoma"><fmt:formatNumber groupingUsed="true"
                                                                                          value="${contract.deliveredVolume}"/> ${contract.uom.readableValue}</font></label>
                                </td>
                            </tr>
                            <tr>
                                <td align="right">
                                    <label><font size="1" face="Tahoma"><b>Duration (Months)</b>:</font></label>
                                </td>
                                <td align="left">
                                    <label><font size="1" face="Tahoma">${contract.duration}</font></label>
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
                <c:if test="${contract.syndicated}">
                    <tr>
                        <td colspan="2">
                            <table>
                                <tr>
                                    <td valign="top" align="right" >
                                        <label for="contractSyndicateTable"><font size="1" face="Tahoma"><b>Syndicated Contracts</b>:</font></label>
                                    </td>
                                    <td width="left">
                                        <table class="tg" id="contractSyndicateTable">
                                            <tr>
                                                <th class="tg-yw4l">Contract</th>
                                                <th class="tg-yw4l">Type</th>
                                                <th class="tg-yw4l">Contractor</th>
                                                <th class="tg-yw4l">Effective Date</th>
                                            </tr>
                                            <tr style="height: 10px;">
                                                <td colspan="4">
                                                </td>
                                            </tr>
                                        </table>
                                    </td>
                                </tr>
                            </table>
                        </td>
                    </tr>
                </c:if>
            </table>
        </fieldset>
    </form>
</div>

</body>
<script type="text/javascript">

    var toolbar = new dhtmlXToolbarObject("toolBarObj");
    setupToolBar(toolbar);

</script>
</html>

