<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>
<%@ page import="com.mps.transfers.domain.model.enums.TransferLifeCycleStates" %>
<%@ page import="com.mps.transfers.domain.model.persistence.DatabaseConnector" %>
<%@ page import="com.mps.transfers.security.web.views.User" %>
<%@ page import="org.hibernate.Session" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.sql.Statement" %>
<%@ page import="java.text.DecimalFormat" %>
<%@ page import="java.text.NumberFormat" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.util.Calendar" %>
<%@ taglib prefix="util" uri="mps-util" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>

<%
    // set content type and xml tag
    out.println("<?xml version=\"1.0\" encoding=\"UTF-8\"?>");
    Session hbmSession = null;
    Connection connection = null;

    // define variables from incoming columnValuesArray
    String posStart = "";
    if (request.getParameter("posStart") != null) {
        posStart = request.getParameter("posStart");
    } else {
        posStart = "0";
    }

    String count = "";
    if (request.getParameter("count") != null) {
        count = request.getParameter("count");
    } else {
        count = "500";
    }

    Statement statement = null;
    ResultSet resultSet = null;
    String locationCondition = "";
    User validUser = (User) session.getAttribute(User.SessionAttributeName);
    SimpleDateFormat dateFormat2 = new SimpleDateFormat("yyyy-MM-dd");
    //boolean isCentralRole = validUser.isAdminUser();
    // if(!isCentralRole){//not a central role, restrict view of transfers to just user's location
    // locationCondition = "";
    // }

    Calendar cal = Calendar.getInstance();

    int ST_DISBURSED = TransferLifeCycleStates.ST_DISBURSED;

    String availableCashQuery = "select tv.availableCash as 'AvailableCash',l.locationName from transfers_vault tv, locations l " +
            "where l.locationId = tv.locationId and tv.latest = true and l.active = true and DATE(tv.transactionTime) = '" + dateFormat2.format(cal.getTime()) + "' and tv.locationId = " + validUser.getLocationId() + ";";

    String openingBalanceQuery = "select tv.availableCash as 'OpeningBalance', l.locationName as 'LOCATION', tv.transactionTime from transfers_vault tv, locations l " +
            "where tv.transactionReference = 'OPENING-BALANCE' and l.locationId = tv.locationId and l.active = true and DATE(tv.transactionTime) = '" + dateFormat2.format(cal.getTime()) + "' and tv.locationId = " + validUser.getLocationId() + ";";

    String in_branch_cashInQuery = "select sum(adjustmentAmount) as 'CashInTotal' from transfers_vault tv, transfers_details td " +
            "where adjustmentType = 'CR' and tv.cancelled=false and td.transferNumber = tv.transactionReference and tv.transactionReference <> 'TRANSFER-IN' and DATE(tv.transactionTime) = '" + dateFormat2.format(cal.getTime()) + "' and tv.locationId = " + validUser.getLocationId() + ";";

    String in_branch_cashOutQuery = "select sum(adjustmentAmount) as 'CashOutTotal' from transfers_vault tv, transfers_details td " +
            "where adjustmentType = 'DR' and td.transferNumber = tv.transactionReference and td.latest = true and cancelled = false  and tv.transactionReference <> 'TRANSFER-OUT' and DATE(tv.transactionTime) = '" + dateFormat2.format(cal.getTime()) + "' and td.reversal = false and tv.locationId = " + validUser.getLocationId() + ";";

    String closingBalanceQuery = "select tv.availableCash as 'ClosingBalance', l.locationName, tv.adjustmentAmount from transfers_vault tv, locations l " +
            "where tv.transactionReference = 'CLOSING-BALANCE' and l.locationId = tv.locationId and l.active = true and DATE(tv.transactionTime) = '" + dateFormat2.format(cal.getTime()) + "' and tv.locationId = " + validUser.getLocationId() + ";";

    String in_branch_reversalsQuery = "select sum(payoutAmt) as 'reversals' from transfers_details td, transfers_vault tv " +
            "where td.reversal = true and td.transferNumber = tv.transactionReference and DATE(creationTime) = '" + dateFormat2.format(cal.getTime()) + "' and tv.locationId = " + validUser.getLocationId() + " and adjustmentType = 'DR' and td.collected = true ";

    String transferInQuery = "select sum(adjustmentAmount) as 'vaultIn' from transfers_vault tv " +
            "where tv.adjustmentType = 'CR' and tv.transfernumber = 'TRANSFER-IN' and DATE(tv.transactionTime) = '" + dateFormat2.format(cal.getTime()) + "' and tv.locationId = " + validUser.getLocationId() + ";";
    String transferOutQuery = "select sum(adjustmentAmount) as 'vaultOut' from transfers_vault tv " +
            "where tv.adjustmentType = 'DR' and tv.transfernumber = 'TRANSFER-OUT' and DATE(tv.transactionTime) = '" + dateFormat2.format(cal.getTime()) + "' and tv.locationId = " + validUser.getLocationId() + ";";

    String closingBalanceEODQuery = "select * from transfers_eod_reconciliations tv, locations l " +
            "where cash_classification =  'CLOSING-BALANCE' and eod_date = '" + dateFormat2.format(cal.getTime()) + "' and tv.locationId = " + validUser.getLocationId() + ";";

    String cancellationQuery = "select sum(adjustmentAmount) as CANCELLATION from transfers_vault tv " +
            "where tv.cancelled=true AND tv.adjustmentType = 'DR' AND DATE(tv.transactionTime) = '" + dateFormat2.format(cal.getTime()) + "' and tv.locationId = " + validUser.getLocationId() + ";";

    try {
        connection = DatabaseConnector.getConnection();

        // Execute the query
        statement = connection.createStatement();
        resultSet = statement.executeQuery(openingBalanceQuery);

        SimpleDateFormat dateFormat = new SimpleDateFormat("MMM dd,yyyy");
        NumberFormat numberFormat = new DecimalFormat("K###,###.00");
        String output = "";
        double openingBalance = 0;
        double vaultIn = 0;
        double cashInTotal = 0;
        double cashOutTotal = 0;
        double reversalsTotal = 0;
        double vaultOut = 0;
        double closingBalance = 0;
        double closingDifference = 0;
        double confirmedAmount = 0;
        double eodAmount = 0;
        double availableCash = 0;
        double cancellation = 0;


        out.write("<rows>");

        //Opening balance presentation
        if (resultSet.wasNull()) {
            out.write("<row id='OPENING-BALANCE'>");
            out.write("<cell>");
            out.write("<![CDATA[<b> Opening Balance</b>" +
                    "<br/> &nbsp; > Amount: " + numberFormat.format(openingBalance) + "]]>");
            out.write("</cell>");
            out.write("</row>");

        } else {

            while (resultSet.next()) {

                openingBalance = resultSet.getDouble("OpeningBalance");
                out.write("<row id='OPENING-BALANCE'>");
                out.write("<cell>");
                out.write("<![CDATA[<b> Opening Balance</b>" +
                        "<br/> &nbsp; > Amount: " + numberFormat.format(openingBalance) + "]]>");
                out.write("</cell>");
                out.write("</row>");
            }

        }

        resultSet.close();

        //Transfers - in presentation

        statement = connection.createStatement();
        resultSet = statement.executeQuery(transferInQuery);

        while (resultSet.next()) {
            vaultIn = resultSet.getDouble("vaultIn");
            out.write("<row id='TRANSFERS-IN'>");
            out.write("<cell>");
            out.write("<![CDATA[<b> Transfers-In</b>" +
                    "<br/> &nbsp; > Amount: " + numberFormat.format(vaultIn) + "]]>");
            out.write("</cell>");
            out.write("</row>");

        }
        resultSet.close();

        //Cash - in presentation
        statement = connection.createStatement();
        resultSet = statement.executeQuery(in_branch_cashInQuery);
        while (resultSet.next()) {
            cashInTotal = resultSet.getDouble("CashInTotal");
            out.write("<row id='CASH-IN'>");
            out.write("<cell>");
            out.write("<![CDATA[<b> Client Cash-In</b>" +
                    "<br/> &nbsp; > Amount: " + numberFormat.format(cashInTotal) + "]]>");
            out.write("</cell>");
            out.write("</row>");
        }
        resultSet.close();

        //Cash out presentation
        statement = connection.createStatement();
        resultSet = statement.executeQuery(in_branch_cashOutQuery);
        while (resultSet.next()) {
            cashOutTotal = resultSet.getDouble("CashOutTotal");

            output = "<![CDATA[<b> Client Cash-Out</b>" +
                    "<br/> &nbsp; > Amount: " + numberFormat.format(cashOutTotal) + "]]>";
            if (cashOutTotal == 0) {
                output = "<![CDATA[<b> Client Cash-Out</b>" +
                        "<br/> &nbsp; > Amount: " + numberFormat.format(cashOutTotal) + "]]>";
            }

            out.write("<row id='CASH-OUT'>");
            out.write("<cell>");
            out.write(output);
            out.write("</cell>");
            out.write("</row>");
        }
        resultSet.close();

        //Reversals presentation
        statement = connection.createStatement();
        resultSet = statement.executeQuery(in_branch_reversalsQuery);
        while (resultSet.next()) {
            reversalsTotal = resultSet.getDouble("reversals");

            output = "<![CDATA[<b> Reversals</b>" +
                    "<br/> &nbsp; > Amount: " + numberFormat.format(reversalsTotal) + "]]>";

            if (reversalsTotal == 0)
                output = "<![CDATA[<b> Reversals</b>" +
                        "<br/> &nbsp; > Amount: " + numberFormat.format(reversalsTotal) + "]]>";

            out.write("<row id='REVERSALS'>");
            out.write("<cell>");
            out.write(output);
            out.write("</cell>");
            out.write("</row>");
        }
        resultSet.close();

        //Transfers out
        statement = connection.createStatement();
        resultSet = statement.executeQuery(transferOutQuery);
        while (resultSet.next()) {
            vaultOut = resultSet.getDouble("vaultOut");

            output = "<![CDATA[<b> Transfers-Out</b>" +
                    "<br/> &nbsp; > Amount: " + numberFormat.format(vaultOut) + "]]>";
            if (vaultOut == 0)
                output = "<![CDATA[<b> Transfers-Out</b>" +
                        "<br/> &nbsp; > Amount: " + numberFormat.format(vaultOut) + "]]>";

            out.write("<row id='TRANSFERS-OUT'>");
            out.write("<cell>");
            out.write(output);
            out.write("</cell>");
            out.write("</row>");
        }
        resultSet.close();

        /**
         * Cancellation
         */

        statement = connection.createStatement();
        resultSet = statement.executeQuery(cancellationQuery);
        if (!resultSet.wasNull()) {
            while (resultSet.next()) {
                cancellation = resultSet.getDouble("CANCELLATION");

                output = "<![CDATA[<b> Cancellation</b>" +
                        "<br/> &nbsp; > Amount: " + numberFormat.format(cancellation) + "]]>";
                if (cancellation == 0)
                    output = "<![CDATA[<b> Cancellation</b>" +
                            "<br/> &nbsp; > Amount: " + numberFormat.format(cancellation) + "]]>";

                out.write("<row id='CANCELLATION'>");
                out.write("<cell>");
                out.write(output);
                out.write("</cell>");
                out.write("</row>");
            }
        } else {

            out.write("<row id='CANCELLATION'>");
            out.write("<cell>");
            out.write("<![CDATA[<b> Cancellation</b>" +
                    "<br/> &nbsp; > Amount: " + numberFormat.format(cancellation) + "]]>");
            out.write("</cell>");
            out.write("</row>");
        }
        resultSet.close();

        //Closing balance presentation
        statement = connection.createStatement();
        resultSet = statement.executeQuery(closingBalanceQuery);
        while (resultSet.next()) {
            closingBalance = resultSet.getDouble("ClosingBalance");
            closingDifference = resultSet.getDouble("tv.adjustmentAmount");
        }
        resultSet.close();

        statement = connection.createStatement();
        resultSet = statement.executeQuery(closingBalanceEODQuery);
        while (resultSet.next()) {
            confirmedAmount = resultSet.getDouble("cash_actual_amount");
            eodAmount = resultSet.getDouble("tv.eod_total_amount");
        }
        resultSet.close();

        statement = connection.createStatement();
        resultSet = statement.executeQuery(availableCashQuery);
        while (resultSet.next()) {
            availableCash = resultSet.getDouble("AvailableCash");
        }
        resultSet.close();

        eodAmount = (eodAmount == 0) ? availableCash : eodAmount;


        out.write("<row id='CLOSING-BALANCE'>");
        out.write("<cell>");
        out.write("<![CDATA[<b> Closing Balance</b>" +
                "<br/> &nbsp; > Expected: " + numberFormat.format(eodAmount) +
                "<br/> &nbsp; > Confirmed: " + numberFormat.format(confirmedAmount) +
                "<br/> &nbsp; > Adjustment: " + numberFormat.format(closingDifference) + "]]>");
        out.write("</cell>");
        out.write("</row>");

        out.write("</rows>");
    } catch (SQLException sqle) {
        sqle.printStackTrace();
    } finally {
        try {
            if (resultSet != null)
                resultSet.close();
            if (statement != null)
                statement.close();
            if (connection != null)
                connection.close();

        } catch (SQLException ex) {
            ex.printStackTrace();
        }
    }

%>
