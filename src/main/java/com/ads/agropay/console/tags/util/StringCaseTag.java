package com.ads.agropay.console.tags.util;

import org.apache.commons.lang3.text.WordUtils;

import java.util.Scanner;
import java.util.logging.Logger;


/**
 * Created by IntelliJ IDEA.
 * User: david.mulenga
 * Date: Dec 15, 2011
 * Time: 10:35:38 AM
 * To change this template use File | Settings | File Templates.
 */
public class StringCaseTag {

    private static final Logger log = Logger.getLogger(StringCaseTag.class.getName());

    public StringCaseTag() {

    }

    public static String formatString(String input) {
        String result = "";
        input = input.trim();
        input = input.toLowerCase();
        Scanner scn = new Scanner(input);

        while (scn.hasNext()) {
            String next = scn.next();

            result += Character.toString(next.charAt(0)).toUpperCase(); //make the first letter

            for (int i = 1; i < next.length(); i++) {
                result += Character.toString(next.charAt(i)); //do nothing with all the other
            }

            result += " ";
        }

        return result.replaceAll("'", "`").trim();
    }

    public static String capitalize(String input) {
        if (input != null) {
            input = input.replaceAll("'", "`");
            input = input.trim();
        }
        return capitalize(input, new char[0]);
    }

    public static String capitalize(String str, char[] delimiters) {
        int delimLen = (delimiters == null ? -1 : delimiters.length);
        if (str == null || str.length() == 0 || delimLen == 0) {
            return str;
        }
        int strLen = str.length();
        StringBuffer buffer = new StringBuffer(strLen);
        boolean capitalizeNext = true;
        for (int i = 0; i < strLen; i++) {
            char ch = str.charAt(i);

            if (isDelimiter(ch, delimiters)) {
                buffer.append(ch);
                capitalizeNext = true;
            } else if (capitalizeNext) {
                buffer.append(Character.toTitleCase(ch));
                capitalizeNext = false;
            } else {
                buffer.append(ch);
            }
        }
        return buffer.toString();
    }

    public static String capitalizeWords(String candidate){
        if(candidate!=null && candidate.length()>0) {
           return WordUtils.capitalize(candidate);
        }
        return candidate;
    }

    private static boolean isDelimiter(char ch, char[] delimiters) {
        if (delimiters == null) {
            return Character.isWhitespace(ch);
        }
        for (int i = 0, isize = delimiters.length; i < isize; i++) {
            if (ch == delimiters[i]) {
                return true;
            }
        }
        return false;
    }

    public static String uppercase(String input) {
        if(input!=null) {
            return input.toUpperCase().replaceAll("'", "`").trim();
        }
        return "";
    }

    public static String lowercase(String input) {
        if(input!=null) {
            return input.toLowerCase().replaceAll("'", "`").trim();
        }
        return "";
    }

    public static String title(String input) {

        String result = "";
        if(input!=null) {

            input = input.toLowerCase();
            Scanner scn = new Scanner(input);

            while (scn.hasNext()) {
                String next = scn.next();

                result += Character.toString(next.charAt(0)).toUpperCase(); //make the first letter

                for (int i = 1; i < next.length(); i++) {
                    result += Character.toString(next.charAt(i)); //do nothing with all the other
                }

                result += " ";
            }
        }
        return result.replaceAll("'", "`").trim();
    }
}
