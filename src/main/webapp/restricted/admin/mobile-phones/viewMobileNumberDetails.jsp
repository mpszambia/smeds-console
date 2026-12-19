<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.views.MobilePhoneNumber" %>
<%@ page import="org.joda.time.DateTime" %>
<%@ page import="java.sql.Timestamp" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<%
    SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yy HH:mm:ss");
    String mobileId = request.getParameter("mobileId");

    String searchField;
    Boolean filterOn;
    String filterText;
    String filter;

    searchField = request.getParameter("searchField");
    searchField = (searchField != null) ? searchField : "";

    filter = request.getParameter("filterOn");
    filter = (filter != null) ? filter : "false";
    filterOn = new Boolean(filter);

    filterText = request.getParameter("filterText");
    filterText = (filterText != null) ? filterText : "";

    MobilePhoneNumber mobilePhoneNumber = ConsoleApplicationCore.getInstance().getBeneficiaryMobileNumberResource().getMobileById(Long.valueOf(mobileId)).getPayload();
    String phoneNumber = mobilePhoneNumber.getPhoneNumber();
    DateTime receiptDate;
    Timestamp timestamp = mobilePhoneNumber.getCreationTime();
    receiptDate = new DateTime(timestamp);


    pageContext.setAttribute("formattedReceiptDate", dateFormat.format(mobilePhoneNumber.getCreationTime()));
    pageContext.setAttribute("phoneNumber", phoneNumber);
    pageContext.setAttribute("mobilePhoneNumber", mobilePhoneNumber);
    pageContext.setAttribute("searchField", searchField);
    pageContext.setAttribute("filterOn", filterOn);
    pageContext.setAttribute("filterText", filterText);
    session.setAttribute(MobilePhoneNumber.class.getName(),mobilePhoneNumber);


%>

<head>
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
    <script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/layout/codebase/dhtmlxcontainer.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid_export.js"/>"></script>



    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/dhtml-form-scripts.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgrid.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/dhtmlxgridcell.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_start.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/datagrid/codebase/ext/dhtmlxgrid_pgn.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>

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
    <script>

        var myToolbar;
        var dhxDataGridView;
        var searchField;
        var filterText;
        var displayRows = 20;
        var brickCount = 30;
        var dataUrl = '<c:url value="messages/sub_scheme_notifications_grid_data.jsp"/>?searchValue=${param.searchValue}&count=' + displayRows;


        function setupNotificationGrid() {
            searchField = "${searchField}";
            filterText = "${filterText}";
            var qString;
            qString = dataUrl + "&searchField=${searchField}&state=${filterText}";
            if(!dhxDataGridView){
                dhxDataGridView = new dhtmlXGridObject('gridbox');
                dhxDataGridView.preventIECaching(true);
                dhxDataGridView.setHeader("&nbsp;,Location,Recipient,Mobile,Status,Queued,Delivered,Attempts,Message");
                dhxDataGridView.setImagePath("<c:url value="/dhtmlx/datagrid/codebase/imgs/" />");
                dhxDataGridView.setSkin("dhx_skyblue");
                dhxDataGridView.setColTypes("img,ro,ro,ro,ro,ro,ro,ro,ro");
                dhxDataGridView.setColSorting("na,str,str,str,str,str,str,str,str");
                dhxDataGridView.setInitWidths("20,120,120,90,60,90,90,60,*");
                dhxDataGridView.setColAlign("center,left,left,left,left,center,center,center,left");
                dhxDataGridView.init();
                dhxDataGridView.attachEvent("onRowSelect", doOnRowSelected);
                dhxDataGridView.attachEvent("onXLS", dataLoadingStarted);
                dhxDataGridView.attachEvent("onXLE", dataLoadingEnded);
            }
            dhxDataGridView.loadXML(qString);
        }

        function exportToExcel() {
            dhxDataGridView.toExcel('/XML2Excel/generate', 'color');
        }

        function dataLoadingStarted(grid_obj) {
            parent.childProgressOn();
        }

        function dataLoadingEnded(grid_obj) {
            parent.childProgressOff();
        }

        function doOnRowSelected(rowID, cellInd) {
            showFarmerDetails(rowID);
        }

        function showFarmerDetails(rowId) {
            parent.loadFarmerMessages(rowId);
        }


        function setupToolBar(toolbar) {

            toolbar.setIconsPath("<c:url value="/images/icons/" />");
            toolbar.setSkin('dhx_skyblue');
            toolbar.addSeparator("sep1", 1);
            toolbar.addButton('btnExcel', 2, "Export", "query-download.png","query-download.png");
            toolbar.setItemToolTip('btnExcel', 'Export to Excel');
            toolbar.addSeparator("sep2", 3);
            toolbar.attachEvent("onClick", onButtonClick);

            return true;
        }

        function hideToolBarItem(itemId) {
            toolbar.hideItem(itemId);
        }

        function showToolBarItem(itemId) {
            toolbar.showItem(itemId);
        }

        function onButtonClick(buttonId) {

            if (buttonId === 'btnExcel') {
                {
                    exportToExcel();
                }
            }
        }

        function saveFieldValue(field){
            var fieldValue = field.value;
            var fieldName = field.id;
            if(fieldValue.length>0){
                disableFieldEditing(field);
                if(ifFieldValueChanged(field,"tempField")){
                    //moduleProgressOn();
                    //save this field
                    var submitUrl = "<c:url value="./actions/actionUpdateMobileNumberAttribute.jsp"/>?fieldName="+fieldName+"&fieldValue=" + fieldValue;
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
                                }else{
                                    //not successful with update, notify user
                                    updateHtmlField(field,newValue,"Message");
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


    </script>

</head>
<c:url var="iconBase" value="/images"/>
<body style="cursor:default" background="<c:url value="/images/body_white.gif"/>" leftmargin="0"
      topmargin="0"
      marginwidth="0" marginheight="0">
<input type="hidden" id="tempField" name="tempField" value="0"/>
<div id="toolbarObj"></div>
<table class="infotableborder" width="100%" border="0" cellspacing="0" cellpadding="0">
    <tr>
        <td>
            <table class="infotable" width="100%" border="0" cellspacing="0" cellpadding="2">
                <tr>
                    <td style="width: 5%;"><img src="<c:url value="/images/icons/biginfo.gif"/>" width="30"
                                                     height="22"></td>
                    <td style="width: 20%;"><b>Shows static mobile number details.</b></td>
                    <td style="width:20%;"></td>
                </tr>
                <tr>
                    <td style="width: 5%;">
                        <a style="cursor:hand;"
                           onclick="enableFieldEditing('phoneNumber')"
                           title="Click here to edit the mobile number">Mobile #:</a></td>
                    <td valign="top" id="phoneNumberHtml">${mobilePhoneNumber.phoneNumber}</td>

                    <td style="width: 15%;">
                        <input style="display: none;"
                               onblur="saveFieldValue(this);"
                               class="textfield_effect"
                               onfocus="highlight(event);"
                               type="text"
                               name="phoneNumber"
                               id="phoneNumber"
                               value="${mobilePhoneNumber.phoneNumber}" maxlength="50">
                    </td>
                    <td style="width:20%; color: red"><div id="phoneNumberMessage"></div></td>
                </tr>
            </table>
        </td>
    </tr>
</table>
<br>
<div id="gridbox" style="width:100%;height:75%;background-color:white;margin:0;padding:0"></div>
<script type="text/javascript">
    myToolbar = new dhtmlXToolbarObject("toolbarObj");
    setupToolBar(myToolbar);
    setupNotificationGrid();
</script>
</body>

