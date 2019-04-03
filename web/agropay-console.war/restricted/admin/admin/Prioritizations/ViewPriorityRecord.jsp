<%@ page import="com.mps.transfers.domain.business.FundsController" %>
<%@ page import="com.mps.transfers.domain.business.SecurityController" %>
<%@ page import="com.mps.transfers.domain.model.enums.VaultAdjustmentType" %>
<%@ page import="com.mps.transfers.domain.model.views.Vault" %>
<%@ page import="com.mps.transfers.security.web.views.User" %>
<%--
  Agility Dataflow Systems.
  User: marcus
  Date: Feb 10, 2010
  Time: 6:43:20 PM
  Purpose:
  To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>

<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%--<%@ taglib prefix="dt" uri="http://jakarta.apache.org/taglibs/datetime-1.0" %>--%>

<html>
<head><title>Vault Display</title>

    <link rel="stylesheet" type="text/css"
          href="<c:url value="/dhtmlx/toolbar/codebase/skins/dhtmlxtoolbar_dhx_skyblue.css"/>">

    <script src="<c:url value="/dhtmlx/codebase/dhtmlxcommon.js"/>"></script>
    <script src="<c:url value="/dhtmlx/toolbar/codebase/dhtmlxtoolbar.js"/>"></script>
    <script src="<c:url value="/dhtmlx/codebase/dhtmlxcontainer.js"/>"></script>

    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <script language="javascript" src="<c:url value="/javascript/NumberToWords.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/gen_Validatorv31.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/scripts.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/ToolBarButtons.js"/>"></script>
    <style>
        BODY {
            border: 0;
            margin: 0;
            cursor: default;
        }
    </style>

    <script type="text/javascript">

        var dhxToolbar;

        function processForm() {
            document.adjustmentForm.submit();
            refreshWindow();
        }

        function displayAdjustForm() {
            var adjustCheckBox = document.getElementById("adjustCheckBox");
            var adjustForm = document.getElementById("adjustForm");
            if (adjustCheckBox.checked) {
                adjustForm.style.display = "block";
                showSaveButton(true);
            } else {
                adjustForm.style.display = "none";
                showSaveButton(false);
            }
        }

        function adjustVault() {
            window.location.replace('AddVaultRecord.jsp?action=new');
        }

        function refreshWindow() {
            var noContextURL = 'NoContext.jsp?displayToolBar=true&refresh=true';
            parent.reloadWindow(noContextURL);
        }


        function setupToolBar(toolbar) {
            dhxToolbar = toolbar;

            toolbar.setIconsPath("<c:url value="/images/icons/" />");
            toolbar.addButton('btnSave', 0, "Save", "document_ok.gif", "document_ok.gif");
            toolbar.setItemToolTip('btnSave', 'Save vault record');
            toolbar.addSeparator("sep", 1);
            toolbar.addButton('btnClose', 2, "Close", "button_close.gif", "button_cancel.gif");
            toolbar.setItemToolTip('btnClose', 'Close');

            showSaveButton(false);

            toolbar.attachEvent("onClick", onButtonClick);

            return true;
        }

        function showSaveButton(isShow) {
            if (isShow) {
                dhxToolbar.showItem('btnSave');
                dhxToolbar.showItem('sep');
            }
            else {
                dhxToolbar.hideItem('btnSave');
                dhxToolbar.hideItem('sep');
            }
        }

        function onButtonClick(buttonId) {
            if (buttonId == 'btnSave') {
                document.forms["adjustmentForm"].submit();
                refreshWindow();
            }
            else if (buttonId == 'btnClose') {
                var contextUrl = 'NoContext.jsp?refresh=true&module=<c:out value="${param.module}"/>&purpose=<c:out value="${param.purpose}"/>';
                parent.loadNoContext(contextUrl);
            }

        }

    </script>
</head>


<%

    String temp = request.getParameter("vaultId");
    boolean recordExists = true;
    boolean latestRecord = true;
    Long recordId;
    Long locationId;
    Vault vault = null;
    User performedBy = null;
    try {

        FundsController fundsController = FundsController.getInstance();

        if (temp == null || temp.equals("") || temp.equals("0")) {
            temp = request.getParameter("locationId");
            if (temp == null || temp.equals("")) {
                vault = new Vault();
                recordExists = false;
                latestRecord = false;
            } else {
                locationId = Long.valueOf(temp);
                vault = fundsController.getVaultByLocationId(locationId);
                recordExists = true;
                latestRecord = true;
            }
        } else {
            recordId = Long.valueOf(temp);
            vault = fundsController.getVaultById(recordId);
            recordExists = true;
            latestRecord = false;
        }

        performedBy = SecurityController.getInstance().getUserById(vault.getUserId());

    } catch (Exception ex) {
        ex.printStackTrace();
    }
    pageContext.setAttribute("vault", vault);
    pageContext.setAttribute("recordExists", recordExists);
    pageContext.setAttribute("latestRecord", latestRecord);

    User currentUser = (User) session.getAttribute(User.SessionAttributeName);

    pageContext.setAttribute("locationId", currentUser.getLocation().getLocationId());
    pageContext.setAttribute("currentUser", currentUser);
    pageContext.setAttribute("performedBy", performedBy);
    pageContext.setAttribute("CREDIT", VaultAdjustmentType.CREDIT);
    pageContext.setAttribute("DEBIT", VaultAdjustmentType.DEBIT);

%>
<c:set var="dateFormat" value="dd MMM yyyy, HH:mm"/>
<body>

<%--Setup toolbar container--%>
<div id="toolBarObj"></div>
<%-- End toolbar container--%>

<tr>
    <td>
        <fieldset style="width:100%;margin-left:8pt;">
            <legend>${vault.latest?"Latest":""} Vault Record</legend>
            <table>
                <tr>
                    <c:choose>
                        <c:when test="${recordExists}">
                            <td>
                                <table>
                                    <tr>
                                        <c:choose>
                                            <c:when test="${vault.availableCash==0}">
                                                <c:set var="fractions" value="2"/>
                                            </c:when>
                                            <c:otherwise>
                                                <c:set var="fractions" value="0"/>
                                            </c:otherwise>
                                        </c:choose>
                                        <td align="left">
                                            <label><font size="1" face="Tahoma"><b>Balance</b>:</font></label>
                                            <label><font size="1" face="Tahoma">K<fmt:formatNumber
                                                    minFractionDigits="${fractions}"
                                                    value="${vault.availableCash}"/></font></label>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td align="left">
                                            <label><font size="1" face="Tahoma"><b>Reference</b>:</font></label>
                                            <label><font size="1"
                                                         face="Tahoma">${vault.transactionReference}</font></label>
                                        </td>
                                    </tr>

                                    <tr>
                                        <td align="left">
                                            <label><font size="1" face="Tahoma"><b>Location</b>:</font></label>
                                            <label><font size="1" face="Tahoma">${param.locationName}</font></label>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td align="left">
                                            <label><font size="1" face="Tahoma"><b>Transaction Time</b>:</font></label>
                                            <label><font size="1" face="Tahoma"><fmt:formatDate
                                                    value="${vault.transactionTime}"
                                                    pattern="${dateFormat}"/></font></label>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td align="left">
                                            <label><font size="1" face="Tahoma"><b>Performed By</b>:</font></label>
                                            <label><font size="1" face="Tahoma">${performedBy.userNames}</font></label>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                            <c:if test="${vault.adjustmentType eq CREDIT || vault.adjustmentType eq DEBIT }">
                                <td>
                                <table>
                                    <tr>
                                        <td align="left">
                                            <label><font size="1" face="Tahoma"><b>Notes</b>:</font></label>
                                            <label><font size="1" face="Tahoma">${vault.adjustmentNotes}</font></label>
                                        </td>
                                    </tr>

                                    <tr>
                                        <td align="left">
                                            <label><font size="1" face="Tahoma"><b>Adjustment Type</b>:</font></label>
                                            <label id="creationTime"><font size="1"
                                                                           face="Tahoma">${vault.adjustmentType}</font></label>
                                        </td>
                                    </tr>
                                    <tr>
                                        <c:choose>
                                            <c:when test="${vault.adjustmentAmount==0}">
                                                <c:set var="fractions" value="2"/>
                                            </c:when>
                                            <c:otherwise>
                                                <c:set var="fractions" value="0"/>
                                            </c:otherwise>
                                        </c:choose>
                                        <td align="left">
                                            <label><font size="1" face="Tahoma"><b>Adjustment Amount</b>:</font></label>
                                            <label><font size="1" face="Tahoma"><b>K<fmt:formatNumber
                                                    minFractionDigits="${fractions}"
                                                    value="${vault.adjustmentAmount}"/></b></font></label>
                                        </td>
                                    </tr>
                                    <tr>
                                        <c:choose>
                                            <c:when test="${vault.clientFunds==0}">
                                                <c:set var="fractions" value="2"/>
                                            </c:when>
                                            <c:otherwise>
                                                <c:set var="fractions" value="0"/>
                                            </c:otherwise>
                                        </c:choose>
                                        <td align="left">
                                            <label><font size="1" face="Tahoma"><b>Client Funds</b>:</font></label>
                                            <label><font size="1" face="Tahoma">K<fmt:formatNumber
                                                    minFractionDigits="${fractions}"
                                                    value="${vault.clientFunds}"/></font></label>
                                        </td>
                                    </tr>
                                    <c:if test="${vault.adjustmentType==CREDIT}">
                                        <tr>
                                            <c:choose>
                                                <c:when test="${vault.transactionFee==0}">
                                                    <c:set var="fractions" value="2"/>
                                                </c:when>
                                                <c:otherwise>
                                                    <c:set var="fractions" value="0"/>
                                                </c:otherwise>
                                            </c:choose>
                                            <td align="left">
                                                <label><font size="1" face="Tahoma"><b>Transaction
                                                    Fees</b>:</font></label>
                                                <label><font size="1" face="Tahoma"><b>K<fmt:formatNumber
                                                        minFractionDigits="${fractions}"
                                                        value="${vault.transactionFee}"/></b></font></label>
                                            </td>
                                        </tr>
                                        <tr>
                                            <c:choose>
                                                <c:when test="${vault.communicationFee==0}">
                                                    <c:set var="fractions" value="2"/>
                                                </c:when>
                                                <c:otherwise>
                                                    <c:set var="fractions" value="0"/>
                                                </c:otherwise>
                                            </c:choose>
                                            <td align="left">
                                                <label><font size="1" face="Tahoma"><b>Communication
                                                    Fees</b>:</font></label>
                                                <label><font size="1" face="Tahoma">K<fmt:formatNumber
                                                        minFractionDigits="${fractions}"
                                                        value="${vault.communicationFee}"/></font></label>
                                            </td>
                                        </tr>
                                    </c:if>
                                </table>
                            </c:if>
                            </td>
                        </c:when>
                        <c:otherwise>
                            <table>
                                <tr>
                                    <td align="left">
                                        <label><font size="1" face="Tahoma"><b>No vault transaction has been recorded
                                            for
                                            this
                                            action.</b></font></label>
                                    </td>
                                </tr>
                            </table>
                        </c:otherwise>
                    </c:choose>
                    <td>
                        <%--<span id="adjustForm" style="display:none">
                                                   <form action="actionSaveVaultAdjustment.jsp" name="adjustmentForm" id="adjustmentForm">
                                                       <input type="hidden" name="locationId" value="${vault.locationId}"/>
                                                       <input type="hidden" name="availableCash" value="${vault.availableCash}"/>
                                                       <legend>Adjust Controls Balance</legend>
                                                       <c:set var="buttonTitle" value="Submit Closing Balance"/>
                                                       <table>
                                                           <tr>
                                                               <td align="right">
                                                                   <label><font size="1" face="Tahoma" color="red"><b>Available Cash</b>:</font></label>
                                                               </td>
                                                               <td align="left">
                                                                   <label><font size="1" face="Tahoma" color="red"><b>K<fmt:formatNumber
                                                                           minFractionDigits="${fractions}" value="${vault.availableCash}"/></b></font></label>
                                                               </td>
                                                           </tr>
                                                           <tr>
                                                               <td align="right">
                                                                   <label><font size="1" face="Tahoma"><b>${param.summaryTitle} New Balance:</b><em><font color="red">*</font></em>&nbsp;K</font></label>
                                                               </td>
                                                               <td align="left">
                                                                   <input tabindex="1" size="40" onkeyup="update('amountWords','actualBalance' );"
                                                                          onblur="this.value=formatCurrency(this.value);" onkeypress="return ensureNumeric(this);"
                                                                          type="text" name="actualBalance" id="actualBalance" class="textfield_effect"/>
                                                               </td>
                                                           </tr>
                                                           <tr>
                                                               <td valign="top" align="right">
                                                                   <label><font size="1" face="Tahoma"><b>In words:</b></font></label>
                                                               </td>
                                                               <td align="left">
                                                                   <textarea tabindex="-1" style="background-color:gainsboro;" class="textarea_effect" readonly="true"
                                                                             rows="3" cols="45" name="amountWords" id="amountWords"></textarea>
                                                               </td>
                                                           </tr>
                                                           <tr>
                                                               <td valign="top" align="right">
                                                                   <label><font size="1" face="Tahoma"><b>Notes:</b><em><font color="red">*</font></em></font></label>
                                                               </td>
                                                               <td align="left">
                                                                   <textarea tabindex="2" class="textarea_effect" rows="5" cols="45" name="notes"
                                                                             id="notes"></textarea>
                                                               </td>
                                                           </tr>
                                                       </table>
                                                   </form>
                                                   </span>--%>
                    </td>
                </tr>
            </table>
        </fieldset>
</body>

<script>
    //	var toolbar = new dhtmlXToolbarObject("toolbarObj");

    //setupToolBar(toolbar);
</script>
</html>