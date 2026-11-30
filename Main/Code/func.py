from .settings import path, sys, pygame, join, asyncio
import io

IS_WEB = sys.platform == "emscripten"
if not IS_WEB:
    import urllib.request, urllib.error, ssl
    from .settings import moderngl
else: import platform

async def get_assets(url, display):
    if IS_WEB:
        file = url.split('/')[-1]
        try:
            display(f'Downloading {file}')
            async with asyncio.timeout(50):  # 50-second limit
                async with platform.fopen(url, "rb") as source:
                    data = source.read()
                display(f"Downloading {file}\nDownloaded {len(data)} bytes from {url}")
                return io.BytesIO(data)
        except TimeoutError:
            display(f"Attempt {file} timed out for {url}", error=True)
        except Exception as e:
            display(f"Downloading {file} failed!\n{e}", error=True)
    else:
        # 1. Real raw direct link to the audio file
        RAW_URL = url
        file_name = url.split('/')[-1]

        display(f"Getting {file_name}...")

        # 2. Add a standard User-Agent header so GitHub doesn't reject urllib
        req = urllib.request.Request(
            RAW_URL, 
            headers={'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)'}
        )

        bytes = None; percent = 0

        try:
            # 3. Request data over the network with an explicit timeout limit
            with urllib.request.urlopen(req, timeout=15) as response:
                # Get the total file size from headers (in bytes)
                total_size = int(response.headers.get('Content-Length', 0))
                
                audio_byte_stream = io.BytesIO()
                downloaded = 0
                block_size = 65536  # Download in 64KB chunks


                display(f"Downloading {file_name}...")

                while True:
                    buffer = response.read(block_size)
                    if not buffer:
                        break

                    downloaded += len(buffer)
                    audio_byte_stream.write(buffer)

                    # Calculate progress bar details if server provided total size
                    if total_size > 0:
                        percent = (downloaded / total_size) * 100
                        display(f"Downloading {file_name}...\n({downloaded / (1024):.1f} KB/{total_size / (1024):.1f} KB) {percent:.1f}%", percent)
                    else:
                        # Fallback if server doesn't provide file size
                        display(f"Downloaded: {downloaded / (1024):.1f} KB...", 100)

                bytes = audio_byte_stream.getvalue()

            return io.BytesIO(bytes)

        except urllib.error.URLError as e:
            try:
                # If it fails specifically due to missing Windows PyInstaller certs, bypass it
                if "CERTIFICATE_VERIFY_FAILED" in str(e.reason):
                    display('Certificate verification failed, using unverified certificate!')
                    unverified_context = ssl._create_unverified_context()
                    with urllib.request.urlopen(req, context=unverified_context, timeout=15) as response:
                        # Get the total file size from headers (in bytes)
                        total_size = int(response.headers.get('Content-Length', 0))
                        
                        audio_byte_stream = io.BytesIO()
                        downloaded = 0
                        block_size = 65536  # Download in 64KB chunks


                        display(f"Downloading {file_name}...")

                        while True:
                            buffer = response.read(block_size)
                            if not buffer:
                                break

                            downloaded += len(buffer)
                            audio_byte_stream.write(buffer)

                            # Calculate progress bar details if server provided total size
                            if total_size > 0:
                                percent = (downloaded / total_size) * 100
                                display(f"Downloading {file_name}...\n({downloaded / (1024):.1f} KB/{total_size / (1024):.1f} KB) {percent:.1f}%", percent)
                            else:
                                # Fallback if server doesn't provide file size
                                display(f"Downloaded: {downloaded / (1024):.1f} KB...", 100)

                        bytes = audio_byte_stream.getvalue()

                    return io.BytesIO(bytes)

            except Exception as err:
                display(f'Download failed {err}', percent, True)

            display(f"\n❌ Network error occurred: {e.reason}\nIf you have an active network, try closing and reopening your browser and clear its network cache.", error=True)
        except Exception as e:
            display(f"\n❌ Unexpected error: {type(e).__name__} {e}", percent, True)
