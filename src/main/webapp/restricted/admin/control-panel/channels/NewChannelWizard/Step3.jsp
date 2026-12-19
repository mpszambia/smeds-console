<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="cookie" uri="mps-cookie" %>

<c:if test="${!empty param.a}">
   <cookie:addCookie name="NewChannelRegChannelname" value="${param.a}"/>
</c:if>
<c:if test="${!empty param.b}">
   <cookie:addCookie name="NewChannelRegChannelcode" value="${param.b}"/>
</c:if>
<c:if test="${!empty param.c}">
   <cookie:addCookie name="NewChannelRegChanneldesc" value="${param.c}"/>
</c:if>


<head>
   <title>UtiliPay Payment Gateway -  New User Registration Wizard <c:forEach begin="1" end="200">&nbsp;</c:forEach></title>
   <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
   <style>BODY { border: 0; margin: 0; cursor: default; }</style>
   <script language="javascript" src="<c:url value="/javascript/BitmapButtons.js"/>"></script>
   <script language="javascript" src="<c:url value="/javascript/Alerts.js"/>"></script>
   <script language="javascript">

     var alertpath='<c:url value="/Dialogs/SystemDialog.jsp"/>';
      var checkOK = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789";

      function checkAlphaNum(checkStr)
      {
         var allValid = true;
         for (i = 0;  i < checkStr.length;  i++)
         {
            ch = checkStr.charAt(i);
            for (j = 0;  j < checkOK.length;  j++)
               if (ch == checkOK.charAt(j))
                  break;
            if (j == checkOK.length)
            {
               allValid = false;
               break;
            }
         }
         return allValid;
      }

      function document.onkeydown()
      {
         var ev=window.event;
         var key=ev.keyCode;
         var tag=ev.srcElement.tagName.toLowerCase();

         if ((tag=="input") && (key==13))
         {
            ev.returnValue=false;
            next();
         }
      }

      function next()
      {
         a=document.getElementById("edamsTransactionType").value;
         b=document.getElementById("terminalId").value;

         if (a == "" || b == "") {
            alertDlg(alertpath, 'dvuExclamation', 'Please complete the required fields!', 0, 0, 'dvuOKOnly');
            return false;
         }

         document.location.replace("Step4.jsp?a=" + a + "&b=" + b );

         /*
         failed=false;
         if(c.length<6 || checkAlphaNum(c)==false)
         {
            alertDlg(alertpath,'dvuExclamation','User name must be at least 6 characters in length and contain only alpha-numberic characters!',0,0,'dvuOKOnly')
            failed=true;
         }
         else
         {

            if(a=="")
            {
               alertDlg(alertpath,'dvuExclamation','You must enter a password!',0,0,'dvuOKOnly');
               failed=true;
            }
            else
            {
               if(a.length<6 || checkAlphaNum(a)==false)
               {
                  alertDlg(alertpath,'dvuExclamation','Password must be at least 6 characters in length and contain only alpha-numberic characters.!',0,0,'dvuOKOnly')
                  failed=true;
               }
            }
         }
         if(!failed)
            document.frames["codeframe"].location.replace("VerifyLoginName.jsp?login="+c);
      }

      function LoginNameOk()
      {
         var a=document.getElementById("password").value;
         var b=document.getElementById("confirm").value;
         var c=document.getElementById("LoginName").value;
		  var email = '<c:out value="${param.d}"/>';
         document.location.replace("Step4.jsp?a="+a+"&b="+b+"&c="+c+"&email="+email);
      }

      */
      }


        function closeWindow() {
            parent.closeWindow();
        }
	</script>
</head>
<body background="<c:url value="/images/body_fill.gif"/>" bgcolor="#FFFFFF" text="#000000" leftmargin="0" topmargin="0" marginwidth="0" marginheight="0">
   <table class="controlbox" style="border: 0px; border-bottom: 1px gray solid; height: 341px;" width="100%" border="0" cellspacing="0" cellpadding="0">
      <tr bgcolor="#FFFFFF" valign="middle">
         <td colspan="2" height="67" valign="middle">
            <br>
            <blockquote><p>
               <b>UtiliPay Payment Gateway -  New Payment Channel Registration.&nbsp;&nbsp;(Step 2 of 3)</b>
               <br>
               &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Creating channel information.
            </p></blockquote>
         </td>
      </tr>
      <tr bgcolor="gray"><td colspan="2" height="1"></td></tr>
      <tr bgcolor="white"><td colspan="2" height="1"></td></tr>
      <tr>
      <td width="164" height="289"><div align="center"><img style="border: 1px inset" src="<c:url value="/images/modIcons/addUserWizard.gif"/>" width="134" height="233"></div></td>
         <td height="289">
            <table width="90%" border="0" cellspacing="0" cellpadding="0" align="center">
               <tr>
                  <td colspan="2">
                     <b>An EDAMS Transaction Type and the Terminals Serial Number will be required for this
                     terminal to transact with UtiliPay Payment Gateway , please enter this information below.</b>
                  </td>
               </tr>
               <tr>
                  <td width="32%" height="28">&nbsp;</td>
                  <td width="68%" height="28">&nbsp;</td>
               </tr>
               <tr>
                  <td width="32%" align="right">EDAMS Transaction Type:&nbsp;&nbsp;</td>
                  <td width="68%">
                     <input type="text" id="edamsTransactionType" size="30" value="<c:out value="${cookie.NewChannelRegEDAMSTransactionType.value}"/>" name="Reg_LoginName" maxlength="64">
                     <font color="#FF0000" size="3"><b><font size="3">*</font></b></font>
                  </td>
               </tr>

               <tr>
                  <td width="32%" align="right">Terminal S/N:&nbsp;&nbsp;</td>
                  <td width="68%">
                  <input type="text" id="terminalId" size="30" value="<c:out value="${cookie.NewChannelRegTerminalId.value}"/>" maxlength="32">
                  <font color="#FF0000" size="3"><b><font size="3">*</font></b></font>
               </td>
               </tr>

            </table>
         </td>
      </tr>
   </table>
   <table border="0" cellspacing="0" cellpadding="0" align="right" width="100%">
      <tr>
         <td style="padding-right: 6px; padding-top: 9px">
            <table border="0" cellspacing="0" cellpadding="0" align="right" >
               <tr onclick="closeWindow();" ONMOUSEDOWN="switchpress(event.toElement)" ONMOUSEOVER="switchon(event.toElement)" ONMOUSEOUT="switchoff(event.toElement)">
                  <td><img src="<c:url value="/images/buttons/button_left.gif"/>"></td>
                  <td class="cursortext" background="<c:url value="/images/buttons/button_middle.gif"/>"><span>&nbsp;&nbsp;Cancel&nbsp;&nbsp;</span></td>
                  <td><img src="<c:url value="/images/buttons/button_right.gif"/>"></td>
               </tr>
            </table>
            <table border="0" cellspacing="0" cellpadding="0" align="right">
               <tr onclick="javascript:next();" ONMOUSEDOWN="switchpress(event.toElement)" ONMOUSEOVER="switchon(event.toElement)" ONMOUSEOUT="switchoff(event.toElement)">
                  <td><img src="<c:url value="/images/buttons/button_left.gif"/>"></td>
                  <td class="cursortext" background="<c:url value="/images/buttons/button_middle.gif"/>"><span>&nbsp;&nbsp;Next >&nbsp;&nbsp;</span></td>
                  <td><img src="<c:url value="/images/buttons/button_right.gif"/>"></td>
               </tr>
            </table>
            <table border="0" cellspacing="0" cellpadding="0" align="right">
               <tr ONSELECTSTART="return false" onclick="javascript:document.location.replace('Step2.jsp')" ONMOUSEDOWN="switchpress(event.toElement)" ONMOUSEOVER="switchon(event.toElement)" ONMOUSEOUT="switchoff(event.toElement)">
                  <td><img src="<c:url value="/images/buttons/button_left.gif"/>"></td>
                  <td class="cursortext" background="<c:url value="/images/buttons/button_middle.gif"/>"><span>&nbsp;&nbsp;< Back&nbsp;&nbsp;</span></td>
                  <td><img src="<c:url value="/images/buttons/button_right.gif"/>"></td>
               </tr>
            </table>
         </td>
      </tr>
   </table>
   <c:set var="iFrameSrc" value="/html/blank.html" />
	<iframe name="codeframe" src="<c:url value="${iFrameSrc}" />" style="position: absolute; top: 0px; left: 0px; width: 0; height: 0; display: none;"></iframe>
   <script language="JavaScript">
      document.getElementById("loginName").focus();
   </script>
</body>
</html>