<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="util" uri="mps-util" %>
<util:noCache/>
<html>
<head>
    <title></title>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <style>
        BODY {
            border: 0;
            margin: 0;
            cursor: default;
        }
    </style>

    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">

    <script src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
    <script src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>
    <script src="<c:url value="/dhtmlx/codebase/dhtmlxcontainer.js"/>"></script>

    <script language="javascript" src="<c:url value="/javascript/ajax.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/ajax-script.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/scripts.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/gen_Validatorv31.js"/>"></script>



</head>
<body >
<form action="#" method="post"id="form1" name="form1">
    <input type="hidden" name="farmerId" id="farmerId" value="<c:out value="${param.farmerId}"/>">
    <input type="hidden" name="assetTypeId" id="assetTypeId" value="<c:out value="${param.assetTypeId}"/>">
    Are You Sure You Want To Unsubscribe Farmer? <br>
    <%--Setup toolbar container--%>
    <div id="toolBarObj"></div>

</form>
</body>
<script language="javascript">



    function ProcessForm(){

        var farmerId = document.getElementById("farmerId").value;
        var url = "<c:url value="actions/actionAddFarmerReportEmail.jsp"/>";
        $.ajax({
            url: url,
            method:"GET",
            data: {farmerId:farmerId,subscribe:false},
            success: function () {
                //alert("Operation succeeded.");
                parent.closeWindow();
            },
            error: function () {
                alert("Operation failed.");
            }
        });

    }


    function setupToolBar(toolbar)
    {
        toolbar.setIconsPath("<c:url value="/images/icons/" />");
        toolbar.addButton('btnSave', 0, "Yes", "check.png", null);
        toolbar.setItemToolTip('btnSave', 'Confirm ');
        toolbar.addSeparator("sep", 1);
        toolbar.addButton('btnCancel', 2, "No", "cancel.png", null);
        toolbar.setItemToolTip('btnCancel', 'Close the dialog');
        toolbar.attachEvent("onClick", onButtonClick);
        return true;
    }

    function hideToolBarItem(itemId) {
        toolbar.hideItem(itemId);
    }

    function showToolBarItem(itemId) {
        toolbar.showItem(itemId);
    }


    function onButtonClick(buttonId)
    {
        if (buttonId === 'btnSave')
        {
            ProcessForm();
        }
        else if (buttonId === 'btnCancel')
        {
            closeWindow();
        }
    }

    function closeWindow() {
        var farmerId = document.getElementById("farmerId").value;
        var assetTypeId = document.getElementById("assetTypeId").value;
        parent.displayAssetFarmers(assetTypeId,farmerId);
        parent.closeWindow();
    }


    var toolbar = new dhtmlXToolbarObject("toolBarObj");
    setupToolBar(toolbar);


</script>
</html>