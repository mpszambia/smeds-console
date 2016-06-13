<%@ page import="com.mps.transfers.domain.business.interfaces.AddressControllerInterface" %>
<%@ page import="com.mps.transfers.domain.business.interfaces.FundsControllerInterface" %>
<%@ page import="com.mps.transfers.domain.model.views.Vault" %>
<%@ page import="com.mps.transfers.security.web.views.Location" %>
<%@ page import="com.mps.transfers.spring.SpringApplicationContext" %>
<%@ page contentType="text/html" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="util" uri="mps-util" %>
<util:noCache/>
<html>
<head>
    <title>Bayport <%=application.getInitParameter("applicationName")%> - Debit Location Cash<c:forEach begin="1" end="200">&nbsp;</c:forEach></title>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <style type="text/css">
        BODY {
            border: 0;
            margin: 0;
            cursor: default;
        }
    </style>
    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">

    <script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>
    <script type="text/javascript" src="<c:url value="/dhtmlx/codebase/dhtmlxcontainer.js"/>"></script>


    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/ToolBarButtons.js"/>"></script>
    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/Alerts.js"/>"></script>
    <script type="text/javascript" language="javascript"
            src="<c:url value="/javascript/gen_Validatorv31.js"/>"></script>
    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/scripts.js"/>"></script>
    <script type="text/javascript" language="javascript" src="<c:url value="/javascript/NumberToWords.js"/>"></script>
    <script type="text/javascript" language="javascript">
        var alertpath = '<c:url value="/Dialogs/SystemDialog.jsp"/>';

        function ProcessForm() {
            if (document.form1.onsubmit()) {
                var locationCash = document.getElementById("locationCash").value;
                var transferOutAmount = document.getElementById("transferOutAmount").value;
                transferOutAmount = Number(transferOutAmount);
                locationCash = Number(locationCash);
                if (transferOutAmount < 1) {
                    alert('Please enter an amount to transfer from the vault.');
                    return false;
                }
                if (transferOutAmount > locationCash) {
                    document.getElementById("transferOutAmount").value = locationCash;
                }
                document.form1.submit();

                var contextUrl = "NoContext.jsp";
                parent.loadNoContext(contextUrl);
            }
        }
        function setupToolBar(toolbar) {

            toolbar.setIconsPath("<c:url value="/images/icons/" />");
            toolbar.addButton('btnSave', 0, "Save and Close", "button_save.gif", null);
            toolbar.setItemToolTip('btnSave', 'Search for a transfer');
            toolbar.addSeparator("sep", 1);
            toolbar.addButton('btnCancel', 2, "Cancel", "button_cancel.gif", null);
            toolbar.setItemToolTip('btnCancel', 'Cancel search');

            toolbar.attachEvent("onClick", onButtonClick);

            return true;
        }

        function onButtonClick(buttonId) {
            if (buttonId == 'btnSave') {
                ProcessForm();
            }
            else if (buttonId == 'btnCancel') {
                parent.closeWindow();
            }
        }
    </script>
</head>
<body bgcolor="#FFFFFF" text="#000000" background="<c:url value="/images/body_fill.gif"/>" leftmargin="0" topmargin="0"
      marginwidth="0" marginheight="0">
<form action="actionDebitOrganizationAccount.jsp" method="post" name="form1">
    <input type="hidden" name="locationId" value="<c:out value="${param.id}"/>">

    <%--Setup toolbar container--%>
    <div id="toolBarObj"></div>
    <%-- End toolbar container--%>
    <%
        Vault vault = null;
        try {
            FundsControllerInterface fundsController = (FundsControllerInterface) SpringApplicationContext.getApplicationContext().getBean("fundsController");

            AddressControllerInterface addressController = (AddressControllerInterface) SpringApplicationContext.getApplicationContext().getBean("addressController");

            Long locationId = new Long(request.getParameter("id"));
            Location location = addressController.getLocationById(locationId);
            pageContext.setAttribute("location", location);

            vault = fundsController.getVaultByLocationId(locationId);
        } catch (Exception ex) {
            ex.printStackTrace();
        }

        pageContext.setAttribute("vault", vault);

    %>
    <table class="controlbox" width="100%">
        <tr>
            <td>
                <FIELDSET style="width:70%;margin-left:8pt;">
                    <LEGEND><c:out value="${location.locationName}"/> Cash :</LEGEND>
                    <table class="fieldbox" width="100%" cellspacing="4">
                        <tr>
                            <td width="32%" align="right">
                                <label for="locationCash"><font size="1" face="Tahoma"><b>Cash on-hand:&nbsp;&nbsp;</b></font></label>
                            </td>
                            <td width="68%">
                                <input type="text" readonly="true" class="textfield_effect_read_only" id="locationCash"
                                       name="locationCash" size="30"
                                       value="<fmt:formatNumber type="currency"
                                                                currencySymbol="K"
                                                                value="${vault.availableCash}"/>" maxlength="50"
                                       style="width:180px">
                            </td>
                        </tr>
                        <tr>
                            <td width="32%" align="right">
                                <label for="transferOutAmount"><font size="1" face="Tahoma"><b>Transfer
                                    Out:&nbsp;&nbsp;</b><em><font
                                        color="red">*</font></em></font></label>
                            </td>
                            <td width="68%">
                                <input onblur="capitalize(amountWords);" tabindex="1" type="text"
                                       class="textfield_effect" id="transferOutAmount" name="transferOutAmount"
                                       onkeypress="return ensureNumeric(this);"
                                       onkeyup=" update('amountWords','transferOutAmount' );" size="30" value="0.00"
                                       onclick="this.value='';" maxlength="50" style="width:180px">
                            </td>
                        </tr>
                        <tr>
                            <td valign="top" width="32%" align="right">
                                <label for="amountWords"><font size="1" face="Tahoma"><b>In
                                    Words:&nbsp;&nbsp;</b></font></label>
                            </td>
                            <td colspan="2" align="left">
                                <textarea class="textarea_effect" readonly="true" rows="4" cols="40" name="amountWords"
                                          id="amountWords"></textarea>
                            </td>
                        </tr>
                        <tr>
                            <td valign="top" width="32%" align="right">
                                <label for="notes"><font size="1"
                                                         face="Tahoma"><b>Notes:&nbsp;&nbsp;</b></font></label>
                            </td>
                            <td colspan="2" align="left">
                                <textarea tabindex="2" class="textarea_effect" rows="4" cols="40" name="notes"
                                          id="notes"></textarea>
                            </td>
                        </tr>
                    </table>
                </FIELDSET>
            </td>
        </tr>
    </table>
</form>
<script type="text/javascript">
    var frmvalidator = new Validator("form1");
    frmvalidator.EnableMsgsTogether();
    frmvalidator.addValidation("transferOutAmount", "req", "Please enter a transfer-out amount");

    var toolbar = new dhtmlXToolbarObject("toolbarObj");

    setupToolBar(toolbar);


</script>
</body>

</html>