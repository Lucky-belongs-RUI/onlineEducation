package com.utils;

import org.apache.commons.lang3.StringUtils;
import org.apache.poi.ss.usermodel.Cell;
import org.apache.poi.ss.usermodel.CellType;
import org.apache.poi.ss.usermodel.DateUtil;
import org.springframework.stereotype.Component;

import java.text.DecimalFormat;
import java.text.SimpleDateFormat;
import java.util.Objects;
import java.util.Random;

@Component
public class CommonUtil {

    /**
     * 获取随机字符串
     */
    public static String getRandomString(Integer num) {
        String base = "abcdefghijklmnopqrstuvwxyz0123456789";
        Random random = new Random();
        StringBuffer sb = new StringBuffer();
        for (int i = 0; i < num; i++) {
            int number = random.nextInt(base.length());
            sb.append(base.charAt(number));
        }
        return sb.toString();
    }

    /**
     * 获取随机验证码
     */
    public static String getRandomNumber(Integer num) {
        String base = "0123456789";
        Random random = new Random();
        StringBuffer sb = new StringBuffer();
        for (int i = 0; i < num; i++) {
            int number = random.nextInt(base.length());
            sb.append(base.charAt(number));
        }
        return sb.toString();
    }

    /**
     * 读取 Excel 单元格内容（POI 5.x 适配：getCellType 返回 CellType 枚举）
     */
    public static String getCellValue(Cell cell) {
        String resultValue = "";
        if (Objects.isNull(cell)) {
            return resultValue;
        }

        CellType cellType = cell.getCellType();
        if (CellType.STRING.equals(cellType)) {
            resultValue = StringUtils.isEmpty(cell.getStringCellValue()) ? "" : cell.getStringCellValue().trim();
        } else if (CellType.BOOLEAN.equals(cellType)) {
            resultValue = String.valueOf(cell.getBooleanCellValue());
        } else if (CellType.NUMERIC.equals(cellType)) {
            Object val = cell.getNumericCellValue();
            String formatDate = "";
            switch (cell.getCellStyle().getDataFormat()) {
                case 14:
                    formatDate = "yyyy-MM-dd";
                    break;
                case 20:
                    formatDate = "HH:mm";
                    break;
                case 21:
                    formatDate = "HH:mm:ss";
                    break;
                case 31:
                    formatDate = "yyyy年MM月dd日";
                    break;
                case 32:
                    formatDate = "HH时mm分";
                    break;
                case 33:
                    formatDate = "HH时mm分mm秒";
                    break;
                case 57:
                    formatDate = "yyyy年MM月";
                    break;
                case 58:
                    formatDate = "MM月dd日";
                    break;
                case 176:
                    formatDate = "yyyy-MM-dd HH:mm:ss";
                    break;
                default:
                    break;
            }
            if (!"".equals(formatDate)) {
                resultValue = new SimpleDateFormat(formatDate).format(DateUtil.getJavaDate((Double) val));
            } else {
                resultValue = new DecimalFormat("#.######").format(cell.getNumericCellValue());
            }
        }
        return resultValue;
    }
}
