<%@ page import="com.ads.agropay.persistence.views.BeneficiaryCard" %>
<%@ page import="com.ads.agropay.persistence.views.BeneficiaryFingerPrint" %>
<%@ page import="java.util.List" %>
<%@ page contentType="text/html" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%
    BeneficiaryCard beneficiaryCard = (BeneficiaryCard) session.getAttribute(BeneficiaryCard.class.getName());
    List<BeneficiaryFingerPrint> beneficiaryFingerPrints = (List<BeneficiaryFingerPrint>) session.getAttribute(BeneficiaryFingerPrint.class.getName());
    pageContext.setAttribute("beneficiaryCard", beneficiaryCard);
    pageContext.setAttribute("beneficiaryFingerPrints", beneficiaryFingerPrints);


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

    <script src="http://maps.googleapis.com/maps/api/js"></script>

    <script type="text/javascript">

        var dhxTabbar,applicationLayout, dhtmlxWin, dhxWins,dhxSatelliteDataGridView,dhxBranchesDataGridView, dhxLayout;
        var satelliteRecordsPerPage = 200;
        var satellitePagesToDisplay = 10;

        var branchRecordsPerPage = 200;
        var branchPagesToDisplay = 10;

        function doOnLoad() {
        }


        function refreshParentGrid() {
            displayLocationFSPGrid(${param.locationId})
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
                    var submitUrl = "<c:url value="../actions/actionUpdateSchemeAttribute.jsp"/>?fieldName="+fieldName+"&fieldValue=" + fieldValue;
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
                                    parent.refreshSchemeGrid();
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
<body onload="doOnLoad();" style="cursor:default; background-color:#e6f5fb;"  background="<c:url value="/images/body_white.gif"/>" marginwidth="0" marginheight="0">
<input type="hidden" id="tempField" name="tempField" value="0"/>
<table class="infotableborder" width="100%" border="0" cellspacing="0" cellpadding="0">
    <tr>
        <td>
            <table class="infotableborder" width="100%" border="0" cellspacing="0" cellpadding="0">
                <tr>
                    <td>
                        <table class="infotable" width="100%" border="1" cellspacing="0" cellpadding="2">
                            <tr>
                                <td valign="top" width="40">
                        <c:if test="${not empty param.moduleIcon}">
                            <img src="<c:url value="/images/modIcons/${param.moduleIcon}"/>" width="32" height="32">
                        </c:if>
                                </td>
                                <td colspan="5" width="100%"><b>${beneficiaryCard.cardNumber} details.</b></td>
                            </tr>
                            <tr>
                                <td style="width: 20px;"></td>
                                <td valign="top">
                                    <b>Storage Type:</b>
                                </td>
                                <td colspan="2">${beneficiaryCard.storageType}</td>
                            </tr>
                            <tr>
                                <td style="width: 20px;"></td>
                                <td valign="top">
                                    <b>NRC:</b>
                                </td>
                                <td colspan="2">${beneficiaryCard.beneficiaryNrc}</td>
                            </tr>
                            <tr>
                                <td style="width: 20px;"></td>
                                <td valign="top">
                                    <b>Active:</b>
                                </td>
                                <td colspan="2">${beneficiaryCard.active}</td>
                            </tr>
                            <tr>
                                <td style="width: 20px;"></td>
                                <td valign="top">
                                    <b>Issued:</b>
                                </td>
                                <td colspan="2">${beneficiaryCard.issued}</td>
                            </tr>
                            <tr>
                                <td style="width: 20px;"></td>
                                <td valign="top">
                                    <b>User Metafile:</b>
                                </td>
                                <td>
                                    ${beneficiaryCard.userMetaFile.length()} bytes
                                </td>
                                <td>
                                    <input type="checkbox" title="Re-Write File" name="reWriteUserFile" value="reWriteUserFile">Re-write<br>
                                </td>
                            </tr>
                            <tr>
                                <td style="width: 20px;"></td>
                                <td valign="top">
                                    <b>Financial Metafile:</b>
                                </td>
                                <td>
                                    ${beneficiaryCard.financialFile.length()} bytes
                                </td>
                                <td>
                                    <input type="checkbox" title="Over-write file" name="overWriteFinancialFile" value="overWriteFinancialFile">Over-write<br>
                                </td>
                            </tr>
                            <tr>
                                <td style="width: 20px;"></td>
                                <td valign="top">
                                    <b>Biometric Data:</b>
                                </td>
                                <td colspan="2">
                                    <table>
                                        <c:forEach var="beneficiaryFingerPrint" items="${beneficiaryFingerPrints}">
                                            <tr>
                                                <td>${beneficiaryFingerPrint.fileId}&nbsp;(${beneficiaryFingerPrint.fingerPrintFile.length()} bytes)&nbsp;--></td>
                                                <td>${beneficiaryFingerPrint.fingerPrintId}/${beneficiaryCard.cardId}&nbsp;</td>
                                            </tr>
                                        </c:forEach>
                                    </table>
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
            </table>
        </td>
    </tr>
</table>
</body>
