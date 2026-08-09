package com.resqcare.controller;

import com.resqcare.dto.response.ApiResponse;
import com.resqcare.service.FileUploadService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.util.HashMap;
import java.util.Map;

@RestController
@RequestMapping("/api/upload")
@RequiredArgsConstructor
@CrossOrigin(origins = "*")
public class UploadController {

    private final FileUploadService fileUploadService;

    @PostMapping("/image")
    public ResponseEntity<ApiResponse<Map<String, String>>> uploadImage(
            @RequestParam("image") MultipartFile file) {
        String fileUrl = fileUploadService.uploadImage(file);
        
        Map<String, String> response = new HashMap<>();
        response.put("url", fileUrl);
        response.put("filename", file.getOriginalFilename());
        
        return ResponseEntity.ok(ApiResponse.success("Image uploaded successfully", response));
    }
}