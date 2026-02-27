# ubuntu/docker dev env

Using docker as a vm instead of pure wsl, allows for sandboxing.

todo
- [x] symlink config files from github
- [x] installing emcc
- [x] figured out nvim plugins setup during build phase with no errors
- [x] fix alacritty flicker on first typed character in the console
- [x] install histos, meaning finish histos errors and publish the crate
- [x] what other packages do we want installed?
    - [x] rust toolkit
    - [] 
- [] how to sandbox the entry volume?? do we want that?
- [] how to install CC and have credentials work automatically?

## instructions

```
docker compose up -d --build

--no-cache (for clean)

docker ps

docker exec -it <container name or id> /bin/bash

```

these commands can be found bundled in `run.ps1`

