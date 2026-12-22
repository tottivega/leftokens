import subprocess,sys
subprocess.run(["ffmpeg","-loglevel","error","-y","-f","x11grab","-video_size","1600x1200","-i",sys.argv[1],"-frames:v","1",sys.argv[2]])
