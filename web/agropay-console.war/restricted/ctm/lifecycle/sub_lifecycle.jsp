<%@ page import="com.mps.transfers.domain.model.enums.TransferLifeCycleStates" %>
<%@ page import="com.mps.transfers.security.web.views.User" %>
<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 22, 2010
  Time: 3:10:12 PM
  To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>


<html>
<head><title>Simple jsp page</title></head>
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.css"/>">
<link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/dhtmlx.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/layout/codebase/skins/dhtmlxlayout_dhx_skyblue.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/windows/codebase/skins/dhtmlxwindows_dhx_skyblue.css"/>">
<link rel="stylesheet" type="text/css"
      href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">

<script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcommon.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/dhtmlx.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxlayout.js"/>"></script>
<script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>

<script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcontainer.js"/>"></script>

<%
    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    /*
TransferController transferController = TransferController.getInstance();
Transfer transfer = transferController.getTransferById(18);
if(transfer != null && transfer.getTransferId()>0)
{
  System.out.println("*** TRANSFER FOUND ");
  System.out.println("*** transfer.getTransferNumber() = " + transfer.getTransferNumber());
  Set<TransferLifecycle> allLifecycle = transfer.getTransferLifecycle();
  Iterator<TransferLifecycle> lifecycleIterator = allLifecycle.iterator();
  System.out.println("LIFECYCLE COUNT: " + allLifecycle.size());
  while (lifecycleIterator.hasNext()) {
      TransferLifecycle loading = lifecycleIterator.next();
      System.out.println("loading.getLifecycleId() : loading.getTransferId() : loading.getStateOut() = " + loading.getLifecycleId() + " : " + loading.getTransferId() + " : " + loading.getStateOut());
  }

  Set<TransferDetails> allDetails  = transfer.getTransferDetails();
  Iterator<TransferDetails> detailsIterator = allDetails.iterator();
  System.out.println("DETAILS COUNT: "+allDetails.size());
  while (detailsIterator.hasNext()) {
      TransferDetails details = detailsIterator.next();
      System.out.println("details.getTransferNumber() : details.getTransferId() : details.getLifecycleId() = " + details.getTransferNumber() + " : "+ details.getTransferId()  + " : " + details.getLifecycleId() );
  }

  Set<TransferValues> values = transfer.getTransferValues();
  Iterator<TransferValues> valuesIterator = values.iterator();
  System.out.println("VALUES COUNT : "+ values.size());
  while (valuesIterator.hasNext()) {
      TransferValues transferValues = valuesIterator.next();
      System.out.println("transferValues.getTransferId() : transferValues.getLifecycleId() = " + transferValues.getTransferId() + " : " + transferValues.getLifecycleId());
  }

}
else{
  System.out.println("*** TRANSFER NOT FOUND ");

}
    */
    pageContext.setAttribute("currentUser", currentUser);
    pageContext.setAttribute("ST_ADJUSTED", TransferLifeCycleStates.ST_ADJUSTED);
    pageContext.setAttribute("ST_CREATED", TransferLifeCycleStates.ST_CREATED);
    pageContext.setAttribute("ST_PENDING_DISPATCH", TransferLifeCycleStates.ST_PENDING_DISPATCH);
    pageContext.setAttribute("ST_PENDING_RECIPIENT_RCPT_PRINT", TransferLifeCycleStates.ST_PENDING_RECIPIENT_RCPT_PRINT);
    pageContext.setAttribute("ST_PENDING_DISBURSAL", TransferLifeCycleStates.ST_PENDING_DISBURSAL);
    pageContext.setAttribute("ST_DISBURSED", TransferLifeCycleStates.ST_DISBURSED);
    pageContext.setAttribute("ST_REVERSED", TransferLifeCycleStates.ST_REVERSED);
    pageContext.setAttribute("ST_CANCELLED", TransferLifeCycleStates.ST_CANCELLED);
    pageContext.setAttribute("ST_RE_DIRECTED", TransferLifeCycleStates.ST_RE_DIRECTED);
    pageContext.setAttribute("ST_CANCELLATION", TransferLifeCycleStates.ST_ROLLBACK);


%>

<script type="text/javascript">

    var dhxModuleLayout, dhxLayoutCenter;
    var dhxToolbar, dhxFilterToolbar;
    var dhtmlxWin;
    var searchField, agentSearch = false;
    var filterText = "*";
    var stateMap;
    var gridUrl = '<c:url value="sub_lifecycle_grid.jsp"/>';


    function setupLayout() {
        setupInnerLayout();
    }

    function remoteLoad(field) {
        searchField = field;

        setupLayout();
    }

    function closeWindow() {
        dhtmlxWin.close();
    }

    function setupInnerLayout() {
        dhxModuleLayout = new dhtmlXLayoutObject(document.body, "1C");
        dhxModuleLayout.cells("a").hideHeader();
        dhxToolbar = dhxModuleLayout.cells("a").attachToolbar();
        setupToolBar(dhxToolbar);
        dhxLayoutCenter = dhxModuleLayout.cells("a").attachLayout("3U");
        setupModuleContentPane(dhxLayoutCenter);

        /**
         * Filter toolbar
         */
        loadSubLifeCycleGrid();
        return true;
    }

    function setupModuleContentPane(layout) {
        layout.cells("a").hideHeader();
        layout.cells("b").hideHeader();
        layout.cells("c").hideHeader();
        layout.cells("a").setWidth(636);
        layout.cells("c").setHeight(250);
        layout.cells("b").attachURL("<c:url value="NoContext.jsp"/>");
        layout.cells("c").attachURL("<c:url value="NoContextTransferDetails.jsp"/>");

    }

    function loadNoContext() {

        dhxLayoutCenter.cells("b").attachURL("<c:url value="NoContext.jsp"/>");
        dhxLayoutCenter.cells("c").attachURL("<c:url value="NoContextTransferDetails.jsp"/>");
    }

    function loadSubLifeCycleGrid() {
        searchField = (searchField != null) ? searchField : "";
        dhxLayoutCenter.cells("a").showHeader();
        dhxLayoutCenter.cells("a").setText("Transfer Lifecycle");


        var url = gridUrl + "?searchField=" + searchField + "&filterText=" + filterText;

        dhxLayoutCenter.cells("a").attachURL(url);
    }

    function setupToolBar(toolbar) {

        stateMap = new Array();

        stateMap["*"] = "ALL";
        stateMap["${ST_CREATED}"] = "Created";
        stateMap["${ST_PENDING_DISPATCH}"] = "In Outbox";
        stateMap["${ST_PENDING_RECIPIENT_RCPT_PRINT}"] = "Pending Pick-up";
        stateMap["${ST_PENDING_DISBURSAL}"] = "Pending Disbursal";
        stateMap["${ST_DISBURSED}"] = "Disbursed";
        stateMap["${ST_REVERSED}"] = "Reversed";
        stateMap["${ST_CANCELLED}"] = "Cancelled";
        stateMap["${ST_RE_DIRECTED}"] = "Re-Directed";
        stateMap["${ST_ADJUSTED}"] = "Adjusted";
        stateMap["${ST_CANCELLATION}"] = "Rolled back";

        var opts = new Array(
            new Array('*', 'obj', 'ALL'),
            new Array('${ST_CREATED}', 'obj', 'Created'),
            new Array('${ST_PENDING_DISPATCH}', 'obj', 'In Outbox'),
            new Array('${ST_PENDING_RECIPIENT_RCPT_PRINT}', 'obj', 'Pending Pick-up'),
            new Array('${ST_PENDING_DISBURSAL}', 'obj', 'Pending Disbursal'),
            new Array('${ST_DISBURSED}', 'obj', 'Disbursed'),
            new Array('${ST_REVERSED}', 'obj', 'Reversed'),
            new Array('${ST_CANCELLED}', 'obj', 'Cancelled'),
            new Array('${ST_RE_DIRECTED}', 'obj', 'Re-Directed'),
            new Array('${ST_ADJUSTED}', 'obj', 'Adjusted'),
            new Array('${ST_CANCELLATION}', 'obj', 'Rolled back')
        );

        if (${currentUser.currentRole.manager}) {
            opts = new Array(
                new Array('*', 'obj', 'ALL'));

        }

        toolbar.setIconsPath("<c:url value="/images/icons/" />");
        toolbar.setSkin('dhx_skyblue');
        toolbar.addButton('btnSearch', 1, "", "view.png", "view.png");
        toolbar.disableItem("btnSearch");

        toolbar.addButtonSelect('btnSelect', 2, "        - Filter -       ", opts, null, null);
        toolbar.addButton('btnLabel', 3, "( ALL )", null, null);
        toolbar.disableItem('btnLabel');

        toolbar.addInput("searchText", 4, "", 200);
        toolbar.setItemToolTip('btnSearch', 'Search for a transfer');
        toolbar.setItemToolTip('searchText', 'Type in search value and hit enter');
        toolbar.addSeparator("sep", 5);

        toolbar.addButton('btnRefresh', 6, "Refresh", "refresh.png", "refresh.png");
        toolbar.setItemToolTip('btnRefresh', 'Refresh the inbox');

        toolbar.addSeparator("sep3", 7);
        toolbar.addButton('btnClose', 8, "Close", "button_close.gif", "button_cancel.gif");
        toolbar.setItemToolTip('btnClose', 'Close');

        toolbar.attachEvent("onClick", onButtonClick);
        toolbar.attachEvent("onEnter", handleEnter);


        return true;
    }

    /**
     *
     * @param itemId
     */
    function handleEnter(itemId) {
        if (itemId == 'searchText') {
            var searchValue = dhxToolbar.getValue(itemId);
            agentSearch = true;
            searchLifecycle(searchValue);
        }
    }

    /**
     *
     * @param searchValue
     */
    function searchLifecycle(searchValue) {
        searchValue = (searchValue != null) ? searchValue : "";

        var url = gridUrl + "?searchField=" + searchValue + "&filterText=" + filterText + "&agentSearch=" + agentSearch;

        dhxLayoutCenter.cells("a").attachURL(url);
    }


    function onButtonClick(buttonId) {

        switch (buttonId) {
            case 'btnRefresh' : {
                loadSubLifeCycleGrid();
            }
                break;

            case 'btnClose' : {
                dhxLayoutCenter.cells("b").attachURL("<c:url value="NoContext.jsp"/> ");
                dhxLayoutCenter.cells("c").attachURL("<c:url value="NoContextTransferDetails.jsp"/>");
            }
                break;
            default: {
                filterText = buttonId;


                var searchValue = dhxToolbar.getValue("searchText");
                searchLifecycle(searchValue);

                setFilterMode(stateMap[buttonId]);
            }
                break;
        }
    }

    function showTransferHistory(params, ignoreDetails) {
        var parameters = params.split("@");

        if (parameters.length > 1) {
            var transferId = parameters[0];
            var transferNumber = parameters[1];
            var collected = parameters[3];
            if (${currentUser.currentRole.manager}) {
                //Display the transfer as the current user does not need to view the entire life cycle of this transfer

                dhxLayoutCenter.cells("b").attachURL("<c:url value="../transfers/viewTransfersFinancialMovement.jsp"/>?transferId=" + transferId + "&transferNumber=" + transferNumber + "&module=loading&collected=" + collected);
            }
            else {
                //Show the transfer's loading
                dhxLayoutCenter.cells("b").attachURL("<c:url value="display_transfer_lifecycle.jsp"/>?params=" + params);
            }
            if (ignoreDetails == 'false') {
                <%--dhxLayoutCenter.cells("c").attachURL("<c:url value="../transfers/viewStaticTransferSummary.jsp"/>?transferId=" + transferId);--%>
                dhxLayoutCenter.cells("c").attachURL("<c:url value="sub_lifecycle_operations.jsp"/>?transferId=" + transferId);
            }

        }
    }

    function setFilterMode(filterMode) {
        dhxToolbar.setItemText('btnLabel', "( " + filterMode + " )");
    }

    function moduleProgressOn() {
        dhxLayoutCenter.cells("a").progressOn();
        dhxLayoutCenter.cells("b").attachURL("<c:url value="NoContext.jsp"/> ");
        dhxLayoutCenter.cells("c").attachURL("<c:url value="NoContextTransferDetails.jsp"/> ");
        dhxLayoutCenter.cells("b").progressOn();
        dhxLayoutCenter.cells("c").progressOn();
    }

    function childProgressOn() {
        dhxLayoutCenter.cells("b").progressOn();
        dhxLayoutCenter.cells("c").progressOn();
    }

    function moduleProgressOff() {
        dhxLayoutCenter.cells("a").progressOff();
        dhxLayoutCenter.cells("b").progressOff();
        dhxLayoutCenter.cells("c").progressOff();

    }

    function childProgressOff() {
        dhxLayoutCenter.cells("b").progressOff();
        dhxLayoutCenter.cells("c").progressOff();

    }

    function reloadTransferGrid(params) {


        /* var transfersGridFrame = dhxLayoutCenter.cells("a").getFrame();
         */
        /**
         * execute setupSubLifeCycleGrid() off sub_loading_grid.jsp.
         */
        /*
         transfersGridFrame.contentWindow.setupSubLifeCycleGrid();*/

        //loadSubLifeCycleGrid();

        showTransferHistory(params, 'true');


    }

</script>

<body onload="setupLayout();"></body>
</html>