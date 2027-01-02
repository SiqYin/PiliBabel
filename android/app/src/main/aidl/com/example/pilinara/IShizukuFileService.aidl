package com.example.pilinara;

import android.os.ParcelFileDescriptor;

interface IShizukuFileService {
    void destroy() = 16777114;
    boolean exists(String path) = 1;
    String listTreeJson(String rootPath, int maxDepth) = 2;
    String readTextFile(String path, int maxBytes) = 3;
    ParcelFileDescriptor openFileReadOnly(String path) = 4;
}
