package com.xworkz.eventDeligation.utils;

import com.xworkz.eventDeligation.dto.DelegateDto;
import org.apache.poi.ss.usermodel.*;
import org.springframework.stereotype.Component;
import org.springframework.web.multipart.MultipartFile;

import java.util.ArrayList;
import java.util.List;

@Component
public class DelegateExcelService {

    public List<DelegateDto> readExcel(MultipartFile file) {

        List<DelegateDto> delegates = new ArrayList<>();

        try (Workbook workbook = WorkbookFactory.create(file.getInputStream())) {

            Sheet sheet = workbook.getSheetAt(0);

            DataFormatter formatter = new DataFormatter();

            // Skip the first row because it contains column headings
            for (int i = 1; i <= sheet.getLastRowNum(); i++) {

                Row row = sheet.getRow(i);

                if (row == null) {
                    continue;
                }

                DelegateDto delegate = new DelegateDto();

                delegate.setName(formatter.formatCellValue(row.getCell(0)).trim());
                delegate.setEmail(formatter.formatCellValue(row.getCell(1)).trim());
                delegate.setContactNumber(formatter.formatCellValue(row.getCell(2)).trim());
                delegate.setDesignation(formatter.formatCellValue(row.getCell(3)).trim());
                delegate.setEmploymentId(formatter.formatCellValue(row.getCell(4)).trim());

                delegates.add(delegate);
            }

        } catch (Exception e) {
            throw new IllegalArgumentException("Unable to read Excel file. Please check its format.");
        }

        return delegates;
    }
}