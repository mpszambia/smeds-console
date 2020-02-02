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
    <script language="javascript" src="<c:url value="/javascript/scripts.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/gen_Validatorv31.js"/>"></script>



</head>
<body bgcolor="#FFFFFF" text="#000000" background="<c:url value="/images/body_fill.gif"/>"
      leftmargin="0"
      topmargin="0"
      marginwidth="0" marginheight="0">
<form action="#" method="post"id="form1" name="form1">
    <sql:setDataSource dataSource="jdbc/ads"/>
    <%--Setup toolbar container--%>
    <div id="toolBarObj"></div>
    <%-- End toolbar container--%>
    <table class="controlbox" width="100%">
        <tr>
            <td>
                <FIELDSET>
                    <LEGEND>Edit Farmer Assets :</LEGEND>
                    <input type="hidden" id="assetId" name="assetId" value="${param.assetId}">
                    <table class="fieldbox" width="100%" cellspacing="4">
                        <tr>
                            <c:set var = "assetId" value = "${param.assetId}"/>

                            <sql:query var="editData" >
                                SELECT CONCAT(b.firstName,' ',b.lastName) AS NAMES, MAX(pay.yieldDate) AS yieldDate,
                                pfa.assetId, pat.assetTypeName,pfa.assetReference, l.locationName, pfa.units, pfa.`creationTime`,pfa.active
                                FROM production_assets pfa
                                LEFT JOIN beneficiaries b ON b.`beneficiaryId` = pfa.`farmerId`
                                LEFT JOIN locations l ON  pfa.locationId = l.locationId
                                LEFT JOIN production_asset_types pat ON  pfa.assetTypeId = pat.assetTypeId
                                LEFT JOIN production_asset_yields pay ON  pfa.assetId = pay.assetId
                                WHERE  pfa.assetId = ?
                                <sql:param value = "${assetId}" />
                            </sql:query>

                            <td width="32%" align="right">
                                <label for="assetReference"><font size="1" face="Tahoma"><b>Asset Reference :&nbsp;&nbsp;</b><em><font
                                        color="red">*</font></em></font></label>
                            </td>
                            <c:forEach items="${editData.rows}" var="editDatas">
                            <td width="68%">

                                <input
                                        autocomplete="false"
                                        onfocus="highlight(event);"
                                        tabindex="3"
                                        type="text"
                                        id="assetReference"
                                        name="assetReference"
                                        size="40"
                                        value="<c:out value="${editDatas.assetReference}" />"
                                >

                            </td>
                        </tr>

                        <tr>
                            <td width="32%" align="right">
                                <label for="assetType"><font size="1" face="Tahoma"><b>Asset Type:&nbsp;&nbsp;</b><em><font
                                        color="red">*</font></em></font></label>
                            </td>

                            <td width="68%">
                                <input
                                        autocomplete="false"
                                        onfocus="highlight(event);"
                                        tabindex="3"
                                        type="text"
                                        id="assetType"
                                        name="assetType"
                                        size="40"
                                        value="<c:out value="${editDatas.assetTypeName}" />"
                                >
                            </td>
                        </tr>


                        <tr>
                            <td width="32%" align="right">
                                <label for="Units"><font size="1" face="Tahoma"><b>Units:&nbsp;&nbsp;</b><em><font
                                        color="red">*</font></em></font></label>
                            </td>

                            <td width="68%">
                                <input
                                        autocomplete="false"
                                        onfocus="highlight(event);"
                                        tabindex="3"
                                        type="text"
                                        id="units"
                                        name="units"
                                        size="40"
                                        value="<c:out value="${editDatas.units}" />"
                                >
                            </td>
                        </tr>

                        <tr>
                            <td width="32%" align="right">
                                <label for="cooperative"><font size="1" face="Tahoma"><b>Cooperative:&nbsp;&nbsp;</b><em><font
                                        color="red">*</font></em></font></label>
                            </td>

                            <td width="68%">
                                <input
                                        autocomplete="false"
                                        onfocus="highlight(event);"
                                        tabindex="3"
                                        type="text"
                                        id="cooperative"
                                        name="cooperative"
                                        size="40"
                                        readonly="readonly"
                                        value="<c:out value="${editDatas.locationName}" />"
                                >
                            </td>
                        </tr>

                        <tr>
                            <td width="32%" align="right">
                                <label for="Owner"><font size="1" face="Tahoma"><b>Owner:&nbsp;&nbsp;</b><em><font
                                        color="red">*</font></em></font></label>
                            </td>

                            <td width="68%">
                                <input
                                        autocomplete="false"
                                        onfocus="highlight(event);"
                                        tabindex="3"
                                        type="text"
                                        id="owner"
                                        name="owner"
                                        size="40"
                                        readonly="readonly"
                                        value="<c:out value="${editDatas.NAMES}" />"
                                >
                            </td>
                        </tr>


                        <tr>
                            <td width="32%" align="right">
                                <label for="DateRegistered"><font size="1" face="Tahoma"><b>Date Registered:&nbsp;&nbsp;</b><em><font
                                        color="red">*</font></em></font></label>
                            </td>

                            <td width="68%">
                                <input
                                        autocomplete="false"
                                        onfocus="highlight(event);"
                                        tabindex="3"
                                        type="text"
                                        id="dateRegistered"
                                        name="dateRegistered"
                                        size="40"
                                        readonly="readonly"
                                        value="<c:out value="${editDatas.creationTime}" />"
                                >
                            </td>
                        </tr>

                        <tr>
                            <td width="32%" align="right">
                                <label for="LastYeildDate"><font size="1" face="Tahoma"><b>Last Yeild Date:&nbsp;&nbsp;</b><em><font
                                        color="red">*</font></em></font></label>
                            </td>

                            <td width="68%">
                                <input
                                        autocomplete="false"
                                        onfocus="highlight(event);"
                                        tabindex="3"
                                        type="text"
                                        id="lastYeildDate"
                                        name="lastYeildDate"
                                        size="40"
                                        readonly="readonly"
                                        value="<c:out value="${editDatas.yieldDate}" />"
                                >
                            </td>
                        </tr>
                        </c:forEach>

                    </table>
                </FIELDSET>
            </td>
        </tr>
    </table>
</form>
<script language="javascript">



    function ProcessForm(){

        var assetReference = document.getElementById("assetReference").value;
        var assetType = document.getElementById("assetType").value;
        var units = document.getElementById("units").value;
        var cooperative = document.getElementById("cooperative").value;
        var owner = document.getElementById("owner").value;
        var dateRegistered = document.getElementById("dateRegistered").value;
        var lastYeildDate = document.getElementById("lastYeildDate").value;

        var assetId = document.getElementById("assetId").value;

        alert("assetReference ="+assetReference+"|"+"assetType ="+assetType+"|"+"units ="+units+"|"+"cooperative ="+cooperative+"|"+"owner ="+owner+"|"+"dateRegistered ="+dateRegistered+"|"+"lastYeildDate ="+lastYeildDate);

        var url = "<c:url value="../actions/actionEditFarmerAssets.jsp"/>";
        $.ajax({
            url: url,
            method:"GET",
            data: {assetId:assetId,assetReference:assetReference,assetType:assetType,units:units,cooperative:cooperative,owner:owner,dateRegistered:dateRegistered,lastYeildDate:lastYeildDate},
            success: function () {
                //alert("passed")
                parent.closeWindow();
            },
            error: function () {
                alert("Operation failed");
            }
        });

    }




    function setupToolBar(toolbar)
    {
        toolbar.setIconsPath("<c:url value="/images/icons/" />");
        toolbar.addButton('btnSave', 0, "Save", "save.png", null);
        toolbar.setItemToolTip('btnSave', 'Save Emails');
        toolbar.addSeparator("sep", 1);
        // toolbar.addButton('btnClose', 2, "Close", "button_cancel.gif", null);
        // toolbar.setItemToolTip('btnClose', 'Close the dialog');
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
        if (buttonId === 'btnSave') {
            ProcessForm();
        }
        else if (buttonId === 'btnCancel'){
            parent.closeWindow();
        }
    }
    function closeWindow() {
        parent.closeWindow();
    }


    var toolbar = new dhtmlXToolbarObject("toolBarObj");
    setupToolBar(toolbar);


</script>
</body>

</html>