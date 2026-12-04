
package com.gara.util;

import java.util.Scanner;
import org.mindrot.jbcrypt.BCrypt;

public class PasswordGenerator {

    public static void main(String[] args) {

        Scanner sc = new Scanner(System.in);

        System.out.print("Nhap mat khau Admin muon tao: ");
        String password = sc.nextLine();

        String hashedPassword = BCrypt.hashpw(
            password,
            BCrypt.gensalt(12)
        );

        System.out.println("Mat khau BCrypt:");
        System.out.println(hashedPassword);

        sc.close();
    }
}
