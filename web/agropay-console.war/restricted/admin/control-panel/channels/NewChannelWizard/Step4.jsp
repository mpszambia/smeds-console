<%@ page import="com.mps.payments.merchants.lwsc.console.services.ConsoleApplicationCore" %>
<%@ page import="com.mps.utilipay.merchants.lwsc.legacy.persistence.LWSCPaymentChannel" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="cookie" uri="mps-cookie" %>

<c:if test="${!empty param.a}">
    <cookie:addCookie name="NewChannelRegEDAMSTransactionType" value="${param.a}"/>
</c:if>
<c:if test="${!empty param.b}">
    <cookie:addCookie name="NewChannelRegTerminalId" value="${param.b}"/>
</c:if>

<sql:setDataSource dataSource="jdbc/ads"/>
<head>
    <title>UtiliPay Payment Gateway - New Payment Channel Registration Wizard <c:forEach begin="1" end="200">&nbsp;</c:forEach></title>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <style>BODY {
        border: 0;
        margin: 0;
        cursor: default;
    }</style>
    <script language="javascript" src="<c:url value="/javascript/BitmapButtons.js"/>"></script>
    <script language="javascript">

        function document.onkeydown() {
            var ev = window.event;
            var key = ev.keyCode;
            var tag = ev.srcElement.tagName.toLowerCase();

            if (key == 13) {
                ev.returnValue = false;
                createPaymentChannel();
            }
        }

        function next() {
            document.location.replace("Step5.jsp");
        }

        function createPaymentChannel() {

            var url = "createPaymentChannel.jsp?channelname=<c:out value="${cookie.NewChannelRegChannelname.value}"/>&channelcode=<c:out value="${cookie.NewChannelRegChannelcode.value}"/>&description=<c:out value="${cookie.NewChannelRegChanneldesc.value}"/>&transactiontype=<c:out value="${param.a}"/>&terminalid=<c:out value="${param.b}"/>";
            document.frames["codeframe"].location.replace(url);
            next();
        }
        function closeWindow() {
            parent.closeWindow();
        }
    </script>
</head>
<body background="<c:url value="/images/body_fill.gif"/>" bgcolor="#FFFFFF" text="#000000" leftmargin="0" topmargin="0"
      marginwidth="0" marginheight="0">
<table class="controlbox" style="border: 0px; border-bottom: 1px gray solid; height: 341px;" width="100%" border="0"
       cellspacing="0" cellpadding="0">
    <tr bgcolor="#FFFFFF" valign="middle">
        <td colspan="2" height="67" valign="middle">
            <br>
            <blockquote><p>
                <b>UtiliPay Payment Gateway - New Payment Channel Registration.&nbsp;&nbsp;(Step 3 of 3)</b>
                <br>
                &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Reviewing your new payment channel details.
            </p></blockquote>
        </td>
    </tr>
    <tr bgcolor="gray">
        <td colspan="2" height="1"></td>
    </tr>
    <tr bgcolor="white">
        <td colspan="2" height="1"></td>
    </tr>
    <tr>
        <td width="164" height="289">
            <div align="center"><img style="border: 1px inset" src="<c:url value="/images/modIcons/addUserWizard.gif"/>"
                                     width="134" height="233"></div>
        </td>
        <td height="289">
            <table width="90%" border="0" cellspacing="0" cellpadding="0" align="center">
                <tr>
                    <td colspan="2">
                        <b>UtiliPay has enough information to create this payment
                            channel. </b>Please review the registration summary as detailed below.
                        If you need to change any details, use the 'Back' button to back-track
                        and make amendments.<b> <br>
                        <br>
                        If the details are correct and you are ready to submit your request,
                        click Finish. </b>
                    </td>
                </tr>
                <tr>
                    <td width="32%" height="28">&nbsp;</td>
                    <td width="68%" height="28">&nbsp;</td>
                </tr>


                <tr>

                    <td colspan="2">
                        <textarea style="width: 100%; font-family: Tahoma; font-size: 10;" readonly id="summary"
                                  rows="8">
                            Channel Name: <c:out
                                value="${cookie.NewChannelRegChannelname.value}"/>
                            Channel Code: <c:out value="${cookie.NewChannelRegChannelcode.value}"/>
                            Description: <c:out value="${cookie.NewChannelRegChanneldesc.value}"/>
                            EDAMS Transaction Type: <c:out value="${param.a}"/>
                            Terminal Id: <c:out value="${param.b}"/>
                        </textarea>
                    </td>
                </tr>
            </table>
        </td>
    </tr>
</table>
<table border="0" cellspacing="0" cellpadding="0" align="right" width="100%">
    <tr>
        <td style="padding-right: 6px; padding-top: 9px">
            <table border="0" cellspacing="0" cellpadding="0" align="right">
                <tr onclick="closeWindow();" ONMOUSEDOWN="switchpress(event.toElement)"
                    ONMOUSEOVER="switchon(event.toElement)" ONMOUSEOUT="switchoff(event.toElement)">
                    <td><img src="<c:url value="/images/buttons/button_left.gif"/>"></td>
                    <td class="cursortext" background="<c:url value="/images/buttons/button_middle.gif"/>"><span>&nbsp;&nbsp;Cancel&nbsp;&nbsp;</span>
                    </td>
                    <td><img src="<c:url value="/images/buttons/button_right.gif"/>"></td>
                </tr>
            </table>
            <table border="0" cellspacing="0" cellpadding="0" align="right">
                <tr onclick="javascript:createPaymentChannel();" ONMOUSEDOWN="switchpress(event.toElement)"
                    ONMOUSEOVER="switchon(event.toElement)" ONMOUSEOUT="switchoff(event.toElement)">
                    <td><img src="<c:url value="/images/buttons/button_left.gif"/>"></td>
                    <td class="cursortext" background="<c:url value="/images/buttons/button_middle.gif"/>"><span>&nbsp;&nbsp;Finish >&nbsp;&nbsp;</span>
                    </td>
                    <td><img src="<c:url value="/images/buttons/button_right.gif"/>"></td>
                </tr>
            </table>
            <table border="0" cellspacing="0" cellpadding="0" align="right">
                <tr ONSELECTSTART="return false"
                    onclick="javascript:document.location.replace('Step3.jsp')"
                    ONMOUSEDOWN="switchpress(event.toElement)" ONMOUSEOVER="switchon(event.toElement)"
                    ONMOUSEOUT="switchoff(event.toElement)">
                    <td><img src="<c:url value="/images/buttons/button_left.gif"/>"></td>
                    <td class="cursortext" background="<c:url value="/images/buttons/button_middle.gif"/>"><span>&nbsp;&nbsp;< Back&nbsp;&nbsp;</span>
                    </td>
                    <td><img src="<c:url value="/images/buttons/button_right.gif"/>"></td>
                </tr>
            </table>
        </td>
    </tr>
</table>
<c:set var="iFrameSrc" value="/html/blank.html"/>

<iframe name="codeframe" src="<c:url value="${iFrameSrc}" />"
        style="position: absolute; top: 0px; left: 0px; width: 0; height: 0; display: none;"></iframe>
</body>
</html>