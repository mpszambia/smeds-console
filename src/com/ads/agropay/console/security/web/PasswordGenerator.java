package com.ads.agropay.console.security.web;


import com.ads.agropay.persistence.security.SecurityConstants;

import java.security.SecureRandom;

/**
 * Created by IntelliJ IDEA.
 * User: david.mulenga
 * Date: Nov 26, 2010
 * Time: 12:43:44 PM
 * To change this template use File | Settings | File Templates.
 */
public class PasswordGenerator {

    private final static char[] numeric = new char[]{'1', '2', '3', '4', '5', '6', '7', '8', '9', '0'};
    private final static char[] lowerCase = new char[]{'a', 'b', 'c', 'd', 'e', 'f', 'g', 'h', 'i', 'j', 'k', 'l', 'm', 'n', 'o', 'p', 'q', 'r', 's', 't', 'u', 'v', 'w', 'x', 'y', 'z'};
    private final static char[] upperCase = new char[]{'A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I', 'J', 'K', 'L', 'M', 'N', 'O', 'P', 'Q', 'R', 'S', 'T', 'U', 'V', 'W', 'X', 'Y', 'Z'};
    private final static char[] alphaNumeric = new char[]{'A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I', 'J', 'K', 'L', 'M', 'N', 'O', 'P', 'Q', 'R', 'S', 'T', 'U', 'V', 'W', 'X', 'Y', 'Z',
            'a', 'b', 'c', 'd', 'e', 'f', 'g', 'h', 'i', 'j', 'k', 'l', 'm', 'n', 'o', 'p', 'q', 'r', 's', 't', 'u', 'v', 'w', 'x', 'y', 'z',
            '1', '2', '3', '4', '5', '6', '7', '8', '9', '0'};
    private final static char[] printableAscii = new char[]{'!', '\"', '#', '$', '%', '(', ')', '*', '+', '-', '.', '/', '\'',
            '1', '2', '3', '4', '5', '6', '7', '8', '9', '0', ':', '<', '=', '>', '?', '@',
            'A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I', 'J', 'K', 'L', 'M', 'N', 'O', 'P', 'Q', 'R', 'S', 'T', 'U', 'V', 'W', 'X', 'Y', 'Z',
            '[', '\\', ']', '^', '_', '`', '{', '|', '}', '~',
            'a', 'b', 'c', 'd', 'e', 'f', 'g', 'h', 'i', 'j', 'k', 'l', 'm', 'n', 'o', 'p', 'q', 'r', 's', 't', 'u', 'v', 'w', 'x', 'y', 'z'};

    public static String generatePassword(String type, String length) {

        StringBuffer password = new StringBuffer();
        int passwordLength = 0;
        int random = 0;


        try {
            SecureRandom wheel = SecureRandom.getInstance("SHA1PRNG");
            length = (length != null) ? length.trim() : SecurityConstants.DEFAULT_PWD_LENGTH;
            passwordLength = Integer.parseInt(length);

            if (type.equalsIgnoreCase(SecurityConstants.ALPHA_NUMERIC)) {
                for (int i = 0; i < passwordLength; i++) {
                    random = wheel.nextInt(alphaNumeric.length);
                    password.append(alphaNumeric[random]);
                }
            } else if (type.equalsIgnoreCase(SecurityConstants.LOWER_CASE)) {
                for (int i = 0; i < passwordLength; i++) {
                    random = wheel.nextInt(lowerCase.length);
                    password.append(lowerCase[random]);
                }
            } else if (type.equalsIgnoreCase(SecurityConstants.NUMERIC)) {
                for (int i = 0; i < passwordLength; i++) {
                    random = wheel.nextInt(numeric.length);
                    password.append(numeric[random]);
                }
            } else if (type.equalsIgnoreCase(SecurityConstants.UPPER_CASE)) {
                for (int i = 0; i < passwordLength; i++) {
                    random = wheel.nextInt(upperCase.length);
                    password.append(upperCase[random]);
                }
            } else if (type.equalsIgnoreCase(SecurityConstants.PRINTABLE_ASCII)) {
                for (int i = 0; i < passwordLength; i++) {
                    random = wheel.nextInt(printableAscii.length);
                    password.append(printableAscii[random]);
                }
            }
        } catch (Exception ex) {
            ex.printStackTrace();
        }
        return password.toString().trim();
    }

    public static void main(String[] args) {
        String length = "15";
        String type = "A";

        String password = generatePassword(type, length);


        System.out.println("password = " + password);
    }

}
