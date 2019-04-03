<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.views.BankBranch" %>
<%@ page import="com.ads.agropay.persistence.views.Organization" %>
<%@ page import="java.util.List" %>

<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="dateFormat" value="dd MMM yyyy"/>

<%
    pageContext.setAttribute("widgetWidth", "47");
    Long bankId = Long.valueOf((request.getParameter("bankId")));
    Organization bank = ConsoleApplicationCore.getInstance().getBankResource().getById(bankId).getPayload();
    List<BankBranch> branches = ConsoleApplicationCore.getInstance().getBankBranchResource().getAllBankBranches(bankId).getPayload().getValues();
    pageContext.setAttribute("bank", bank);
    pageContext.setAttribute("branches", branches);


%>

<html>
<head>
    <title>ADS - View ROD</title>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <style>
        .findercontexttable {
            border-left: 10px #F7F7FF solid;
            border-top: 5px #F7F7FF solid;
            border-bottom: 5px #F7F7FF solid;
            background-color: #F7F7FF;
        }

        .findercontexttableborder {
            border-left: 1px #9CBEE7 solid;
            border-right: 1px #9CBEE7 solid;
            border-top: 1px #9CBEE7 solid;
            border-bottom: 1px #9CBEE7 solid;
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
    <script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/datagrid/codebase/skins/dhtmlxgrid_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn_bricks.css"/>">

    <script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgridcell.js"/>"></script>
    <script type="text/javascript"
            src="<c:url value="/dhtmlx/datagrid/codebase/excells/dhtmlxgrid_excell_combo.js"/>"></script>
    <script type="text/javascript"
            src="<c:url value="/dhtmlx/datagrid/codebase/excells/dhtmlxgrid_excell_grid.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_start.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>
    <%--<script language="javascript" src="<c:url value="/javascript/AltFrameLoader.js"/>"></script>--%>
    <script language="javascript" src="<c:url value="/javascript/WindowTracking.js"/>"></script>
    <script language="javascript">

        var barr = new Array();
        var dhtmlxWin, dhxWins, dhxSatelliteDataGridView, dhxBranchesDataGridView;
        var satelliteRecordsPerPage = 200;
        var satellitePagesToDisplay = 10;

        var branchRecordsPerPage = 200;
        var branchPagesToDisplay = 10;
        var selectedBranchId;
        window.onunload = new Function("closeWins();");

        function toggle(src) {
            var codeframe = parent.document.getElementById("codeframe");
            var el = document.getElementById(src);
            if (el.style.display == "none") {
                el.style.display = "block";
                codeframe.src = "SetToggles.jsp?box=" + el.id + "&val=0";
            }
            else {
                el.style.display = "none";
                codeframe.src = "SetToggles.jsp?box=" + el.id + "&val=1";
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
            displayBankBranches(${param.bankId})
        }

        function displayBankBranches(bankId) {

            var qString = "<c:url value="bankBranchesGridData.jsp"/>?bankId=" + bankId;
            if (dhxBranchesDataGridView) {
                dhxBranchesDataGridView.clearAll();
            } else {
                dhxBranchesDataGridView = new dhtmlXGridObject('branchesGrid');
                dhxBranchesDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
                dhxBranchesDataGridView.setSkin("dhx_skyblue");
                dhxBranchesDataGridView.setHeader("#,&nbsp;,Branch,District,Town,Satellite Count");
                dhxBranchesDataGridView.setColTypes("ro,img,co,ro,ro,ro");
                dhxBranchesDataGridView.setColSorting("int,na,str,str,str,str");
                dhxBranchesDataGridView.setInitWidths("45,20,200,100,100,100");
                dhxBranchesDataGridView.setColAlign("right,left,left,left,left,left");
                dhxBranchesDataGridView.enablePaging(true, branchRecordsPerPage, branchPagesToDisplay, "branchesPagingArea", true, "branchesinfoArea");
                dhxBranchesDataGridView.setPagingSkin("bricks");
                dhxBranchesDataGridView.init();
                dhxBranchesDataGridView.attachEvent("onRowDblClicked", displayBranchEditor);
                dhxBranchesDataGridView.attachEvent("onRowSelect", displayBranchSatellites);
                dhxBranchesDataGridView.attachEvent("onXLS", dataLoadingStarted);
                dhxBranchesDataGridView.attachEvent("onXLE", dataLoadingEnded);
            }
            if (bankId != 0) {
                dhxBranchesDataGridView.loadXML(qString);
            }
        }

        function displayBranchSatellites(branchId) {
            selectedBranchId = branchId;
            var qString = "<c:url value="branchSatelliteGridData.jsp"/>?branchId=" + branchId;
            if (dhxSatelliteDataGridView) {
                //do nothing
                dhxSatelliteDataGridView.clearAll();
            } else {
                dhxSatelliteDataGridView = new dhtmlXGridObject('satelliteGrid');
                dhxSatelliteDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
                dhxSatelliteDataGridView.setSkin("dhx_skyblue");
                dhxSatelliteDataGridView.setColSorting("int,na,str,str,str,");
                dhxSatelliteDataGridView.setHeader("#,&nbsp;,Branch Satellites,Pending Payments,Payment Value,Change");
                dhxSatelliteDataGridView.setInitWidths("45,20,200,120,120,90");
                dhxSatelliteDataGridView.setColAlign("right,left,left,left,left,center");
                dhxSatelliteDataGridView.setColTypes("ro,img,ro,ro,ro,ch");
                dhxSatelliteDataGridView.init();
                dhxSatelliteDataGridView.attachEvent("onRowSelect", displaySatelliteSummary);
                dhxSatelliteDataGridView.attachEvent("onCheck", updateSatelliteServiceLink);
                dhxSatelliteDataGridView.attachEvent("onXLS", dataLoadingStarted);
                dhxSatelliteDataGridView.attachEvent("onXLE", dataLoadingEnded);
            }
            if (branchId != 0) {
                dhxSatelliteDataGridView.loadXML(qString);
            }
        }

        function displayBranchEditor(branchId, columnId) {
            var srcURL = "<c:url value="editBankBranch.jsp"/>?branchId=" + branchId;
            dhxWins = new dhtmlXWindows();
            dhtmlxWin = dhxWins.createWindow("launchWinDialog", 0, 0, 500, 275);
            dhtmlxWin.attachURL(srcURL);
            dhtmlxWin.setText("Branch Edit");
            dhtmlxWin.button("park").hide();
            dhtmlxWin.centerOnScreen();
            dhtmlxWin.denyResize();

        }


        function displaySatelliteSummary(rowId, columnId) {

        }

        function moduleProgressOn() {
            //parent is sub_confirmations.jsp
            parent.moduleProgressOn();
        }

        function moduleProgressOff() {
            //parent is sub_confirmations.jsp
            parent.moduleProgressOff();
        }

        function updateSatelliteServiceLink(satelliteId, columnId, state) {
            moduleProgressOn();
            var url = "<c:url value="actionUpdateSatelliteServiceLink.jsp"/>?bankBranchId=" + selectedBranchId + "&satelliteId=" + satelliteId + "&state=" + state;
            var ajaxRequest = GetBrowserXMLHttpRequest();

            // Create a function that will receive data sent from the server
            ajaxRequest.onreadystatechange = function () {
                if (ajaxRequest.readyState == 4) {
                    var response = ajaxRequest.responseText;
                    response = response.trim();
                    var resultList = response.split('|');
                    if (resultList.length > 1) {
                        var code = resultList[0];
                        if (code == 0) {
                            //update successful, refresh satellite grid
                            displayBranchSatellites(selectedBranchId);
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

        function dataLoadingStarted(grid_obj) {
            //parent is sub_confirmations.jsp
            parent.moduleProgressOn();
        }

        function dataLoadingEnded(grid_obj) {
            //parent is sub_confirmations.jsp
            //clearSatelliteCheckBoxes(0);
            //parent is sub_confirmations.jsp
            parent.moduleProgressOff();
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


    </script>
</head>
<body style="cursor:default" leftmargin="8" topmargin="8" marginwidth="0" marginheight="0">
<table width="${widgetWidth}%">
    <tr>
        <td valign="top" width="${widgetWidth}%">
            <table style="cursor: hand;" onClick="toggle('ViewUserBox1');" width="100%" border="0" cellspacing="0"
                   cellpadding="0">
                <tr>
                    <td width="100%" colspan="2"><b>Administrative Tasks</b></td>
                </tr>
            </table>
            <table id=ViewUserBox1
                   class="findercontexttableborder"
                   width="100%"
                   border="0" cellspacing="0" cellpadding="0">
                <tr>
                    <td>
                        <table class="findercontexttable" width="100%" border="0" cellspacing="0" cellpadding="2">
                            <tr>
                                <td style="border-right: 1px #9CBEE7 solid;" width=20><img
                                        src="<c:url value="/images/icons/information.png"/>" width="16" height="16">
                                </td>
                                <td>&nbsp;<a
                                        onclick="launchDHXWindow(500, 400, 'editBank.jsp?bankId=${param.bankId}', 0, 'Edit Bank')"
                                        title="Edit ${bank.organizationCode}">Edit ${bank.organizationName}</a></td>
                            </tr>
                            <tr>
                                <td style="border-right: 1px #9CBEE7 solid;" width=20></td>
                                <td style="border-right: 1px #9CBEE7 solid;">Branch Count:</td>
                            </tr>
                            <tr>
                                <td style="border-right: 1px #9CBEE7 solid;"></td>
                            </tr>
                            <tr>
                                <td style="border-right: 1px #9CBEE7 solid;"></td>
                            </tr>
                            <tr>
                                <td style="border-right: 1px #9CBEE7 solid;"></td>
                            </tr>
                            <tr>
                                <td style="border-right: 1px #9CBEE7 solid;"></td>
                            </tr>
                            <tr>
                                <td style="border-right: 1px #9CBEE7 solid;"></td>
                            </tr>
                        </table>
                    </td>
                </tr>
            </table>
        </td>
    </tr>
</table>

<BR>
<div id="branchesGrid"
     style="width:${widgetWidth}%;height:60%;background-color:white;position: relative;float: left;"></div>
<div id="satelliteGrid"
     style="width:${widgetWidth+5}%;height:60%;background-color:white;position: relative;float: left;"></div>
<div id="branchesPagingArea"></div>
<div id="branchesinfoArea"></div>

</body>
<script type="text/javascript">
    displayBankBranches(${param.bankId});
    displayBranchSatellites(0);
</script>
</html>