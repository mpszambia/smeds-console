<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.Scheme" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<html>
<head>
    <title></title>
    <style type="text/css">BODY {
        border: 0;
        margin: 0;
        cursor: default;
    }</style>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/scripts.js"/>"></script>
    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/util.js"/>"></script>
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">
    <link rel="stylesheet" type="text/css" href="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.css"/>">
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/windows/codebase/skins/dhtmlxwindows_dhx_skyblue.css"/>">

    <script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcontainer.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/windows/codebase/dhtmlxwindows.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/windows/codebase"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/ajax.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/submission.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/javascript/scripts.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/gen_Validatorv31.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/ajax.js"/>"></script>

    <%
        User currentUser = (User) session.getAttribute(User.SessionAttributeName);
        Scheme scheme = (Scheme) session.getAttribute(Scheme.class.getName());
        pageContext.setAttribute("currentUser",currentUser);
        pageContext.setAttribute("scheme",scheme);

    %>

</head>
<body>
<div id="form1" style="position:absolute; width:100%; height:90%; overflow:auto">
    <form method="POST" action="#" name="createSchemeForm" id="createSchemeForm" class="mpsform">
        <input type="hidden" name="createdBy" id="createdBy" value="${currentUser.userId}"/>
        <input type="hidden" name="commodityId" id="commodityId" value="-1"/>
        <input type="hidden" name="schemeAllocation" id="schemeAllocation" value="${scheme.creditAmount}"/>
        <c:set var="iFrameSrc" value="/html/blank.html"/>
        <iframe name="codeframe" src="<c:url value="${iFrameSrc}" />"
                style="position: absolute; top: 0; left: 0; width: 0; height: 0; display:none"></iframe>
        <%--start form here--%>
        <%--place toolbar here--%>
        <div id="mainToolBarObj"></div>
        <div id="toolBarObj"></div>
        <table width="60%">
            <tr>
                <td colspan="2">&nbsp;</td>
            </tr>
            <tr>
                <td width="33%" valign="top">
                    <%--this section is displayed if the vehicle already exists within the system--%>
                    <FIELDSET style="width:100%;height: 100%;  vertical-align:top">
                        <legend>${scheme.schemeName} Adhoc Credit Form</legend>
                        <table>
                            <tr>
                                <td width="40%" align="right">
                                    <label for="farmerNrc">Farmer NRC:<em><font
                                            color="red">*</font></em></label>
                                </td>
                                <td align="left">
                                    <input tabindex="2"
                                           size="30"
                                           class="textfield_effect"
                                           name="farmerNrc"
                                           id="farmerNrc"
                                           onkeyup="restrictToAlphaNumericUpper(this);"
                                           onfocus="highlight(event);"
                                           onblur="retrieveTransactedAmount();"
                                    />
                                </td>
                            </tr>
                            <tr>
                                <td width="40%" align="right">
                                   Current Expenditure:
                                </td>
                                <td width="40%" align="left">
                                    <div id="currentExpenditure" style="font-weight: bold">K0.00</div>
                                </td>
                            </tr>
                            <tr>
                                <td width="40%" align="right">
                                    Credit Limit:
                                </td>
                                <td width="40%" align="left">
                                    <div id="creditLimit" style="font-weight: bold;color: red">K0.00</div>
                                </td>
                            </tr>
                            <tr>
                                <td width="40%" align="right">
                                    <label for="creditAmount">Credit Amount: K<em><font
                                            color="red">*</font></em></label>
                                </td>
                                <td align="left">
                                    <input tabindex="2"
                                           size="30"
                                           class="textfield_effect"
                                           name="creditAmount"
                                           id="creditAmount"
                                           onfocus="highlight(event);"
                                            />
                                </td>
                            </tr>
                        </table>
                    </FIELDSET>
                </td>
            </tr>
        </table>
    </form>
</div>

</body>
<script>

    function retrieveTransactedAmount() {


        var farmerNrc;
        farmerNrc = document.getElementById("farmerNrc").value;
        var url = "<c:url value="actions/actionRetrieveFarmerExpenditure.jsp"/>?farmerNrc="+farmerNrc;
        var ajaxRequest = GetBrowserXMLHttpRequest();
        // Create a function that will receive data sent from the server
        ajaxRequest.onreadystatechange = function () {
            if (ajaxRequest.readyState === 4) {
                parent.progressBarOff("c");
                var response = ajaxRequest.responseText;
                response = response.trim();
                var resultList = response.split('|');
                if (resultList.length > 1) {
                    var code = resultList[0];
                    if (code === '0') {
                        //update successful, refresh satellite grid
                        var expenditure = resultList[1];
                        document.getElementById("currentExpenditure").innerText = "K"+expenditure;
                        var schemeAllocation = document.getElementById("schemeAllocation").value;
                        if(expenditure < schemeAllocation){
                            document.getElementById("currentExpenditure").style.color = "green";
                        }else{
                            document.getElementById("currentExpenditure").style.color = "red";
                        }
                        var creditLimit = (schemeAllocation - expenditure);
                        document.getElementById("creditLimit").innerText = "K"+creditLimit;
                        disableField('farmerNrc');
                    } else {
                        //not successful with update, notify user
                        alert(resultList[1]);
                    }
                }
            }
        };
        if(!isEmpty(farmerNrc)) {
            parent.progressBarOn("c");
            ajaxRequest.open("GET", url, true);
            ajaxRequest.send(null);
        }else{
            alert("Enter an NRC to proceed.");
        }


    }

    function enableField(fieldName){
        var field = document.getElementById(fieldName);
        field.disabled = false;
    }
    function disableField(fieldName){
        var field = document.getElementById(fieldName);
        field.disabled = true;
    }

    function createAdhocCredit() {
        var farmerNrc, creditAmount;
        farmerNrc = document.getElementById("farmerNrc").value;
        creditAmount = document.getElementById("creditAmount").value;
        var url = "<c:url value="actions/actionCreateCardCredit.jsp"/>?farmerNrc=" + farmerNrc + "&creditAmount="+creditAmount;
        var ajaxRequest = GetBrowserXMLHttpRequest();
        // Create a function that will receive data sent from the server
        ajaxRequest.onreadystatechange = function () {
            if (ajaxRequest.readyState === 4) {
                var response = ajaxRequest.responseText;
                response = response.trim();
                var resultList = response.split('|');
                if (resultList.length > 1) {
                    var code = resultList[0];
                    if (code === '0') {
                        refreshForm();
                    } else {
                        //not successful with update, notify user
                        alert(resultList[1]);
                    }
                }
            }
        };

        ajaxRequest.open("GET", url, true);
        ajaxRequest.send(null);
    }



    function isBlank(str) {
        return (!str || /^\s*$/.test(str));
    }

    function isEmpty(str) {
        return (!str || 0 === str.length);
    }

    function refreshForm(){
        document.getElementById('farmerNrc').enabled = true;
        document.getElementById('farmerNrc').value = "";
        location.reload();
    }

    function onButtonClick(buttonId) {
        if (buttonId === 'btnCancel') {
            refreshForm();
        } else if (buttonId === 'btnSave') {
            createAdhocCredit();
        }
    }


    function setupToolBar(toolbar) {

        toolbar.setIconsPath("<c:url value="/images/icons/" />");
        toolbar.addButton('btnSave', 0, "Save", "save.png", "save.png");
        toolbar.setItemToolTip('btnSave', 'Save new scheme');
        toolbar.addSeparator("sep", 1);

        toolbar.addButton('btnCancel', 4, "Clear", "button_cancel.gif", "button_cancel.gif");
        toolbar.setItemToolTip('btnCancel', 'Clear this form');
        toolbar.attachEvent("onClick", onButtonClick);

        return true;
    }

    function hideToolBarItem(itemId) {
        toolbar.hideItem(itemId);
    }

    function showToolBarItem(itemId) {
        toolbar.showItem(itemId);
    }

    function initiateValidator() {
        frmValidator = new Validator("createSchemeForm");
        frmValidator.EnableMsgsTogether();
    }


    var frmValidator;
    var toolbar = new dhtmlXToolbarObject("toolBarObj");
    setupToolBar(toolbar);

    document.getElementById("farmerNrc").onkeyup = function() {
        var val = this.value.replace(/\D/g, '');
        var newVal = '';

        if(val.length > 7) {
            this.value = val;
        }

        if((val.length > 6) && (val.length < 9)) {
            newVal += val.substr(0, 6) + '/';
            val = val.substr(6);
        }

        if (val.length > 8) {
            newVal += val.substr(0, 6) + '/';
            newVal += val.substr(6, 2) + '/';
            val = val.substr(8);
        }

        newVal += val;
        this.value = newVal;
    };


</script>
</html>