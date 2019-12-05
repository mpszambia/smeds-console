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
                    <LEGEND>Edit Farmer Report Email Address :</LEGEND>
                    <table class="fieldbox" width="100%" cellspacing="4">
                        <tr>
                            <c:set var = "farmerId" value = "${param.farmerId}"/>

                            <sql:query var="editData" >
                                SELECT  pri,
                                CASE
                                WHEN sec = pri THEN NULL
                                ELSE sec
                                END AS sec,
                                CASE
                                WHEN ter = pri THEN NULL
                                WHEN ter = sec THEN NULL
                                ELSE ter
                                END AS ter
                                FROM  (
                                SELECT  SUBSTRING_INDEX(recipientEmails, ',', 1) AS pri,
                                SUBSTRING_INDEX(SUBSTRING_INDEX(recipientEmails, ',', 2), ',', -1) AS sec,
                                SUBSTRING_INDEX(SUBSTRING_INDEX(recipientEmails, ',', 3), ',', -1) AS ter
                                FROM  report_subscriptions_xref
                                WHERE subscriberId = ?
                                ) a;
                                <sql:param value = "${farmerId}" />
                            </sql:query>

                            <td width="32%" align="right">
                                <label for="primaryEmailAddress"><font size="1" face="Tahoma"><b>Primary :&nbsp;&nbsp;</b><em><font
                                        color="red">*</font></em></font></label>
                            </td>

                            <td width="68%">
                                <input type="hidden" id="farmerId" name="farmerId" value="${param.farmerId}">
                                <input
                                        autocomplete="false"
                                        onfocus="highlight(event);"
                                        tabindex="3"
                                        type="text"
                                        id="primaryEmailAddress"
                                        name="primaryEmailAddress"
                                        size="40"
                                <c:forEach items="${editData.rows}" var="editDatas">
                                        value="<c:out value="${editDatas.pri}" />"
                                </c:forEach>
                                        >

                            </td>
                        </tr>

                        <tr>
                            <td width="32%" align="right">
                                <label for="secondaryEmailAddress"><font size="1" face="Tahoma"><b>Secondary :&nbsp;&nbsp;</b><em><font
                                        color="red">*</font></em></font></label>
                            </td>

                            <td width="68%">
                                <input
                                        autocomplete="false"
                                        onfocus="highlight(event);"
                                        tabindex="3"
                                        type="text"
                                        id="secondaryEmailAddress"
                                        name="secondaryEmailAddress"
                                        size="40"
                                <c:forEach items="${editData.rows}" var="editDatas">
                                        value="<c:out value="${editDatas.sec}" />"
                                </c:forEach>
                                >
                            </td>
                        </tr>


                        <tr>
                            <td width="32%" align="right">
                                <label for="tertiaryEmailAddress"><font size="1" face="Tahoma"><b>Tertiary:&nbsp;&nbsp;</b><em><font
                                        color="red">*</font></em></font></label>
                            </td>

                            <td width="68%">
                                <input
                                        autocomplete="false"
                                        onfocus="highlight(event);"
                                        tabindex="3"
                                        type="text"
                                        id="tertiaryEmailAddress"
                                        name="tertiaryEmailAddress"
                                        size="40"
                                <c:forEach items="${editData.rows}" var="editDatas">
                                        value="<c:out value="${editDatas.ter}" />"
                                </c:forEach>
                                >
                            </td>
                        </tr>

                    </table>
                </FIELDSET>
            </td>
        </tr>
    </table>
</form>
<script language="javascript">



    function ProcessForm(){

        var primaryEmailAddress = document.getElementById("primaryEmailAddress").value;
        var secondaryEmailAddress = document.getElementById("secondaryEmailAddress").value;
        var tertiaryEmailAddress = document.getElementById("tertiaryEmailAddress").value;

        var farmerId = document.getElementById("farmerId").value;

        // validation if field is empty do not add the comma
        if(primaryEmailAddress.toString() === "" ){
            alert('Please Fill In Email Field(s)');
            return false;
        }

        if(secondaryEmailAddress.toString() !== "" ){
            secondaryEmailAddress = ","+secondaryEmailAddress;
        } else {
            secondaryEmailAddress = "";
        }

        if(tertiaryEmailAddress.toString() !== "" ){
            tertiaryEmailAddress = ","+tertiaryEmailAddress;
        } else {
            tertiaryEmailAddress = "";
        }



        var recipientEmails = primaryEmailAddress+secondaryEmailAddress+tertiaryEmailAddress;

        //var recipientEmails = primaryEmailAddress+secondaryEmailAddress+tertiaryEmailAddress;
        var formData = new FormData();

        formData.append('farmerId', farmerId);
        formData.append('recipientEmails', recipientEmails);

        var saveFarmerReportEmailAddressUrl = "<c:url value="actions/actionAddFarmerReportEmail.jsp"/>";


        // Use `jQuery.ajax` method
        $.ajax({
            url: saveFarmerReportEmailAddressUrl,
            method: "POST",
            enctype: 'multipart/form-data',
            data: formData,
            processData: false,
            contentType: false,
            success: function () {
                //success


            },
            error: function () {
                //fail
                alert("fail");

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