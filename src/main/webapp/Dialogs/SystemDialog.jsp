<%@ page contentType="text/html" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<c:url var="iconBase" value="/images"/>
<c:choose>
    <c:when test="${param.icon == 'dvuCritical'}">
        <c:set var="pageTitle" value="${param.appTitle} - Error"/>
        <c:set var="imageName" value="forbidden.png"/>
    </c:when>
    <c:when test="${param.icon == 'dvuQuestion'}">
        <c:set var="pageTitle" value="${param.appTitle}"/>
        <c:set var="imageName" value="question.png"/>
    </c:when>
    <c:when test="${param.icon == 'dvuExclamation'}">
        <c:set var="pageTitle" value="${param.appTitle}"/>
        <c:set var="imageName" value="warning.png"/>
    </c:when>
    <c:when test="${param.icon == 'dvuInformation'}">
        <c:set var="pageTitle" value="${param.appTitle}"/>
        <c:set var="imageName" value="information.png"/>
    </c:when>
    <c:otherwise>
        <c:set var="pageTitle" value="Invalid dialog type"/>
        <c:set var="imageName" value="error.png"/>
    </c:otherwise>
</c:choose>

<head>
    <title>
        <c:choose>
            <c:when test="${empty pageTitle}">
                Mobile Payment Solutions - Payments Platform
            </c:when>
            <c:otherwise>
                <c:out value="${pageTitle}"/>
            </c:otherwise>
        </c:choose>
        <c:forEach begin="1" end="200">&nbsp;</c:forEach>
    </title>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <script language="javascript" src="<c:url value="/javascript/BitmapButtons.js"/>"></script>
    <script language="javascript">
        var hndOpener = window.dialogArguments;
        function btnClick(val) {
            if (val)
                returnVal = val.toLowerCase();
            else
                returnVal = "";

            hndOpener.sDialogReturn = returnVal;
            window.close();
        }

        function window
        .onload()
        {
            tblMain.style.display = "block";
        }
    </script>
</head>
<body bgcolor="#FFFFFF" leftmargin="0" topmargin="0" marginwidth="0" marginheight="0">
<table class="whitebox" width="100%" border="0" cellspacing="0" cellpadding="0" height="100%" id="tblMain"
       style="display:none;">
<tr>
    <td colspan="2" height="1" bgcolor="white"></td>
</tr>
<tr>
    <td colspan="2" height="1" bgcolor="white"></td>
</tr>
<tr>
    <td width=100>
        <div align=center><img src='<c:url value="/images/sysDialogImages/${imageName}"/>' width='32' height='32'>
        </div>
    </td>
    <td style=" padding-right: 12px;"><c:out value="${param.Msg}" escapeXml="false"/></td>
</tr>
<tr valign="middle">
    <td style="border-top:1px #666666 solid" colspan="2" height="45">
        <table class="plainbox" border="0" cellspacing="0" cellpadding="0" align="center">
            <tr>
                <td>
                    <c:choose>
                        <c:when test="${param.btns == 'dvuOKOnly'}">
                            <table border="0" cellspacing="0" cellpadding="0" align="left">
                                <tr onselectstart="return false" onClick="javascript:btnClick('Okay');"
                                    onMouseDown="switchpress(event.toElement)"
                                    onMouseOver="switchon(event.toElement)" onMouseOut="switchoff(event.toElement)"
                                    onMouseUp="switchoff(event.toElement)">
                                    <td><img src="<c:out value="${iconBase}"/>/buttons/button_left.gif"></td>
                                    <td class="cursortext"
                                        background="<c:out value="${iconBase}"/>/buttons/button_middle.gif"
                                        width="35" align="center"><span><nobr>OK</nobr></span></td>
                                    <td><img src="<c:out value="${iconBase}"/>/buttons/button_right.gif"></td>
                                </tr>
                            </table>
                        </c:when>
                        <c:when test="${param.btns == 'dvuOKCancel'}">
                            <table border="0" cellspacing="0" cellpadding="0" align="left">
                                <tr onselectstart="return false" onClick="javascript:btnClick('Okay');"
                                    onMouseDown="switchpress(event.toElement)"
                                    onMouseOver="switchon(event.toElement)" onMouseOut="switchoff(event.toElement)"
                                    onMouseUp="switchoff(event.toElement)">
                                    <td><img src="<c:out value="${iconBase}"/>/buttons/button_left.gif"></td>
                                    <td class="cursortext"
                                        background="<c:out value="${iconBase}"/>/buttons/button_middle.gif"
                                        width="35" align="center"><span><nobr>OK</nobr></span></td>
                                    <td><img src="<c:out value="${iconBase}"/>/buttons/button_right.gif"></td>
                                </tr>
                            </table>
                            <table border="0" cellspacing="0" cellpadding="0" align="left">
                                <tr onselectstart="return false" onClick="javascript:btnClick('Cancel');"
                                    onMouseDown="switchpress(event.toElement)"
                                    onMouseOver="switchon(event.toElement)" onMouseOut="switchoff(event.toElement)"
                                    onMouseUp="switchoff(event.toElement)">
                                    <td><img src="<c:out value="${iconBase}"/>/buttons/button_left.gif"></td>
                                    <td class="cursortext"
                                        background="<c:out value="${iconBase}"/>/buttons/button_middle.gif"
                                        width="35" align="center"><span><nobr>Cancel</nobr></span></td>
                                    <td><img src="<c:out value="${iconBase}"/>/buttons/button_right.gif"></td>
                                </tr>
                            </table>
                        </c:when>
                        <c:when test="${param.btns == 'dvuAbortRetryIgnore'}">
                            <table border="0" cellspacing="0" cellpadding="0" align="left">
                                <tr onselectstart="return false" onClick="javascript:btnClick('Abort');"
                                    onMouseDown="switchpress(event.toElement)"
                                    onMouseOver="switchon(event.toElement)" onMouseOut="switchoff(event.toElement)"
                                    onMouseUp="switchoff(event.toElement)">
                                    <td><img src="<c:out value="${iconBase}"/>/buttons/button_left.gif"></td>
                                    <td class="cursortext"
                                        background="<c:out value="${iconBase}"/>/buttons/button_middle.gif"
                                        width="35" align="center"><span><nobr>Abort</nobr></span></td>
                                    <td><img src="<c:out value="${iconBase}"/>/buttons/button_right.gif"></td>
                                </tr>
                            </table>
                            <table border="0" cellspacing="0" cellpadding="0" align="left">
                                <tr onselectstart="return false" onClick="javascript:btnClick('Retry');"
                                    onMouseDown="switchpress(event.toElement)"
                                    onMouseOver="switchon(event.toElement)" onMouseOut="switchoff(event.toElement)"
                                    onMouseUp="switchoff(event.toElement)">
                                    <td><img src="<c:out value="${iconBase}"/>/buttons/button_left.gif"></td>
                                    <td class="cursortext"
                                        background="<c:out value="${iconBase}"/>/buttons/button_middle.gif"
                                        width="35" align="center"><span><nobr>Retry</nobr></span></td>
                                    <td><img src="<c:out value="${iconBase}"/>/buttons/button_right.gif"></td>
                                </tr>
                            </table>
                            <table border="0" cellspacing="0" cellpadding="0" align="left">
                                <tr onselectstart="return false" onClick="javascript:btnClick('Ignore');"
                                    onMouseDown="switchpress(event.toElement)"
                                    onMouseOver="switchon(event.toElement)" onMouseOut="switchoff(event.toElement)"
                                    onMouseUp="switchoff(event.toElement)">
                                    <td><img src="<c:out value="${iconBase}"/>/buttons/button_left.gif"></td>
                                    <td class="cursortext"
                                        background="<c:out value="${iconBase}"/>/buttons/button_middle.gif"
                                        width="35" align="center"><span><nobr>Ignore</nobr></span></td>
                                    <td><img src="<c:out value="${iconBase}"/>/buttons/button_right.gif"></td>
                                </tr>
                            </table>
                        </c:when>
                        <c:when test="${param.btns == 'dvuYesNoCancel'}">
                            <table border="0" cellspacing="0" cellpadding="0" align="left">
                                <tr onselectstart="return false" onClick="javascript:btnClick('Yes');"
                                    onMouseDown="switchpress(event.toElement)"
                                    onMouseOver="switchon(event.toElement)" onMouseOut="switchoff(event.toElement)"
                                    onMouseUp="switchoff(event.toElement)">
                                    <td><img src="<c:out value="${iconBase}"/>/buttons/button_left.gif"></td>
                                    <td class="cursortext"
                                        background="<c:out value="${iconBase}"/>/buttons/button_middle.gif"
                                        width="35" align="center"><span><nobr>Yes</nobr></span></td>
                                    <td><img src="<c:out value="${iconBase}"/>/buttons/button_right.gif"></td>
                                </tr>
                            </table>
                            <table border="0" cellspacing="0" cellpadding="0" align="left">
                                <tr onselectstart="return false" onClick="javascript:btnClick('No');"
                                    onMouseDown="switchpress(event.toElement)"
                                    onMouseOver="switchon(event.toElement)" onMouseOut="switchoff(event.toElement)"
                                    onMouseUp="switchoff(event.toElement)">
                                    <td><img src="<c:out value="${iconBase}"/>/buttons/button_left.gif"></td>
                                    <td class="cursortext"
                                        background="<c:out value="${iconBase}"/>/buttons/button_middle.gif"
                                        width="35" align="center"><span><nobr>No</nobr></span></td>
                                    <td><img src="<c:out value="${iconBase}"/>/buttons/button_right.gif"></td>
                                </tr>
                            </table>
                            <table border="0" cellspacing="0" cellpadding="0" align="left">
                                <tr onselectstart="return false" onClick="javascript:btnClick('Cancel');"
                                    onMouseDown="switchpress(event.toElement)"
                                    onMouseOver="switchon(event.toElement)" onMouseOut="switchoff(event.toElement)"
                                    onMouseUp="switchoff(event.toElement)">
                                    <td><img src="<c:out value="${iconBase}"/>/buttons/button_left.gif"></td>
                                    <td class="cursortext"
                                        background="<c:out value="${iconBase}"/>/buttons/button_middle.gif"
                                        width="35" align="center"><span><nobr>Cancel</nobr></span></td>
                                    <td><img src="<c:out value="${iconBase}"/>/buttons/button_right.gif"></td>
                                </tr>
                            </table>
                        </c:when>
                        <c:when test="${param.btns == 'dvuYesNo'}">
                            <table border="0" cellspacing="0" cellpadding="0" align="left">
                                <tr onselectstart="return false" onClick="javascript:btnClick('Yes');"
                                    onMouseDown="switchpress(event.toElement)"
                                    onMouseOver="switchon(event.toElement)" onMouseOut="switchoff(event.toElement)"
                                    onMouseUp="switchoff(event.toElement)">
                                    <td><img src="<c:out value="${iconBase}"/>/buttons/button_left.gif"></td>
                                    <td class="cursortext"
                                        background="<c:out value="${iconBase}"/>/buttons/button_middle.gif"
                                        width="35" align="center"><span><nobr>Yes</nobr></span></td>
                                    <td><img src="<c:out value="${iconBase}"/>/buttons/button_right.gif"></td>
                                </tr>
                            </table>
                            <table border="0" cellspacing="0" cellpadding="0" align="left">
                                <tr onselectstart="return false" onClick="javascript:btnClick('No');"
                                    onMouseDown="switchpress(event.toElement)"
                                    onMouseOver="switchon(event.toElement)" onMouseOut="switchoff(event.toElement)"
                                    onMouseUp="switchoff(event.toElement)">
                                    <td><img src="<c:out value="${iconBase}"/>/buttons/button_left.gif"></td>
                                    <td class="cursortext"
                                        background="<c:out value="${iconBase}"/>/buttons/button_middle.gif"
                                        width="35" align="center"><span><nobr>No</nobr></span></td>
                                    <td><img src="<c:out value="${iconBase}"/>/buttons/button_right.gif"></td>
                                </tr>
                            </table>
                        </c:when>
                        <c:when test="${param.btns == 'dvuRetryCancel'}">
                            <table border="0" cellspacing="0" cellpadding="0" align="left">
                                <tr onselectstart="return false" onClick="javascript:btnClick('Retry');"
                                    onMouseDown="switchpress(event.toElement)"
                                    onMouseOver="switchon(event.toElement)" onMouseOut="switchoff(event.toElement)"
                                    onMouseUp="switchoff(event.toElement)">
                                    <td><img src="<c:out value="${iconBase}"/>/buttons/button_left.gif"></td>
                                    <td class="cursortext"
                                        background="<c:out value="${iconBase}"/>/buttons/button_middle.gif"
                                        width="35" align="center"><span><nobr>Retry</nobr></span></td>
                                    <td><img src="<c:out value="${iconBase}"/>/buttons/button_right.gif"></td>
                                </tr>
                            </table>
                            <table border="0" cellspacing="0" cellpadding="0" align="left">
                                <tr onselectstart="return false" onClick="javascript:btnClick('Cancel');"
                                    onMouseDown="switchpress(event.toElement)"
                                    onMouseOver="switchon(event.toElement)" onMouseOut="switchoff(event.toElement)"
                                    onMouseUp="switchoff(event.toElement)">
                                    <td><img src="<c:out value="${iconBase}"/>/buttons/button_left.gif"></td>
                                    <td class="cursortext"
                                        background="<c:out value="${iconBase}"/>/buttons/button_middle.gif"
                                        width="35" align="center"><span><nobr>Cancel</nobr></span></td>
                                    <td><img src="<c:out value="${iconBase}"/>/buttons/button_right.gif"></td>
                                </tr>
                            </table>
                        </c:when>
                        <c:otherwise>
                            <table border="0" cellspacing="0" cellpadding="0" align="left">
                                <tr onselectstart="return false" onClick="javascript:btnClick('Retry');"
                                    onMouseDown="switchpress(event.toElement)"
                                    onMouseOver="switchon(event.toElement)" onMouseOut="switchoff(event.toElement)"
                                    onMouseUp="switchoff(event.toElement)">
                                    <td><img src="<c:out value="${iconBase}"/>/buttons/button_left.gif"></td>
                                    <td class="cursortext"
                                        background="<c:out value="${iconBase}"/>/buttons/button_middle.gif"
                                        width="35" align="center"><span><nobr>Retry</nobr></span></td>
                                    <td><img src="<c:out value="${iconBase}"/>/buttons/button_right.gif"></td>
                                </tr>
                            </table>
                        </c:otherwise>
                    </c:choose>
                </td>
            </tr>
        </table>
    </td>
</tr>
</table>
</body>
</html>
