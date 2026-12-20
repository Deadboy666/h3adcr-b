#!/usr/bin/env bash

	headcrab_logo(){
	  cat << 'EOF'

 _     _____           _                _     
| |__ |___ /  __ _  __| | ___ _ __     | |__  
| '_ \  |_ \ / _` |/ _` |/ __| '__|____| '_ \ 
| | | |___) | (_| | (_| | (__| | |_____| |_) |
|_| |_|____/ \__,_|\__,_|\___|_|       |_.__/ 
Rootless Steam Compatibity Layer for SLSsteam
EOF
}                                            
   #Headcrab Compatibile Client Versions
    Headcrab_x86_64_Ver=1797451042
    Headcrab_Aarch64_Ver=1797451042
    
    #Paths
    SCRIPT_DIR="$(dirname "$(realpath "$0")")"
	ApplicationDirectory="$HOME/.local/share/applications"
	IconDirectory="$HOME/.local/share/icons/hicolor/48x48/apps"
    SteamInstallDir="$HOME/.steam/steam"
    FlatpakCloudRedirectDir="$HOME/.var/app/com.valvesoftware.Steam/.local/share/CloudRedirect"
	FlatpakSteamInstallDir="$HOME/.var/app/com.valvesoftware.Steam/.steam/steam"
    FlatpakSLSsteamInstallDir="$HOME/.var/app/com.valvesoftware.Steam/.local/share/SLSsteam"
    FlatpakSLSsteamConfigDir="$HOME/.var/app/com.valvesoftware.Steam/.config/SLSsteam"
    CloudRedirectDir="$HOME/.local/share/CloudRedirect"
	SLSsteamInstallDir="$HOME/.local/share/SLSsteam"
    SLSsteamConfigDir="$HOME/.config/SLSsteam"
    InstallDir="$SCRIPT_DIR/SLSsteam_Download/bin"
    Headcrab_Downgrader_Path="$HOME/.headcrab"
	
	#URL'S
	LinuxClientManifest="https://runn.i.ng/Deadboy666/SteamTracking/refs/heads/headcrab/ClientManifest/steam_client_steamrt64"
    DeckClientManifest="https://runn.i.ng/Deadboy666/SteamTracking/refs/heads/headcrab/ClientManifest/steam_client_steamdeck_stable_steamrt64"
	Aarch64ClientManifest="https://runn.i.ng/Deadboy666/SteamTracking/refs/heads/headcrab/ClientManifest/steam_client_steamdeck_stable_linuxarm64"
	Headcrab_Native="https://runn.i.ng/Deadboy666/h3adcr-b-modul3s/refs/heads/main/headcrab_native.sh"
    Headcrab_Native_CR="https://runn.i.ng/Deadboy666/h3adcr-b-modul3s/refs/heads/cr-test/headcrab_native.sh"
	Headcrab_Flatpak="https://runn.i.ng/Deadboy666/h3adcr-b-modul3s/refs/heads/main/headcrab_flatpak.sh"
    Headcrab_Flatpak_CR="https://runn.i.ng/Deadboy666/h3adcr-b-modul3s/refs/heads/cr-test/headcrab_flatpak.sh"
	Headcrab_Client="https://runn.i.ng/Deadboy666/SteamTracking/refs/heads/master/ClientExtracted/steam.sh"
	netsockx86_64="https://runn.i.ng/yesyes0649/steamnetsock-patch/releases/download/latest/fix.so" 
	#netsockaarch64="placeholder" # This will need fixed by the time its merged in main currently netsock is x86_64 so the lib will fail on aarch64 installs
	cloudredirect="https://runn.i.ng/crghofficial/cloudredirect/blob/gh-pages/cloudredirect.flatpakrepo"
    flathub="https://dl.flathub.org/repo/flathub.flatpakrepo"
    Sources="https://cdn.jsdelivr.net/gh/Deadboy666/h3adcr-b-modul3s@refs/heads/main/stable-sources.txt"
	Headcrab_Updater="https://runn.i.ng/Deadboy666/h3adcr-b-modul3s/refs/heads/main/headcrab.desktop"
	Headcrab_Icon="https://runn.i.ng/Deadboy666/h3adcr-b-modul3s/refs/heads/main/headcrab.png"
	
    read_os_release(){
        local f
        OS_ID=""
        OS_ID_LIKE=""
        for f in /etc/os-release /usr/lib/os-release; do
            [ -r "$f" ] || continue
            . "$f"
            break
        done
        OS_ID=${ID:-}
        OS_ID_LIKE=${ID_LIKE:-}
    }

	whatarch(){
        local arch
        arch=$(uname -m)
        if [ "$arch" = "x86_64" ]; then
            export SLSARCH="x86_64"
        else [ "$arch" = "aarch64" ]
            export SLSARCH="AArch64"
        fi
    }
    whatarch

	checkcompatver() {
        local arch
        arch=$(uname -m)
        if [ "$arch" = "x86_64" ]; then
            export HeadcrabCompatibleClientVer="$Headcrab_x86_64_Ver"
        else [ "$arch" = "aarch64" ]
            export HeadcrabCompatibleClientVer="$Headcrab_Aarch64_Ver"
        fi
    }
    checkcompatver
	
	armadacheck(){
        read_os_release
        [ "$OS_ID" = "armada" ]
    }
	
	anatasecheck(){
        read_os_release
        [ "$OS_ID" = "anatase" ]
    }
	
    archcheck(){
        read_os_release
        case " $OS_ID $OS_ID_LIKE " in
            *" arch "*|*" cachyos "*) return 0 ;;
        esac
        return 1
        }

    debiancheck(){
        read_os_release
        case " $OS_ID $OS_ID_LIKE " in
            *" debian "*|*" ubuntu "*) return 0 ;;
        esac
        return 1
        }   

    steamoscheck(){
        read_os_release
        [ "$OS_ID" = "steamos" ]
        }
		
	voidcheck(){
        read_os_release
        [ "$OS_ID" = "void" ]
        }
	
	cachyoscheck(){
        read_os_release
        [ "$OS_ID" = "cachyos" ]
        }
		
	bazzitecheck(){
        read_os_release
        [ "$OS_ID" = "bazzite" ]
        }
    
    flatpakcheck(){
        [ -d "$FlatpakSteamInstallDir" ]
        }
    
    crconfigcheck(){
      whereSLSsteamconfig || return 1
        grep -F "DisableCloud: no" config.yaml &> /dev/null
        }
		
		SetupHeadcrab_Updater(){
		mkdir -p "$ApplicationDirectory"
		mkdir -p "$IconDirectory"
		cd "$IconDirectory"/
		wget -O headcrab.png "$Headcrab_Icon" &> /dev/null
		cd "$ApplicationDirectory"/
			wget -O headcrab.desktop "$Headcrab_Updater" &> /dev/null
		    chmod +x headcrab.desktop
			update-desktop-database "$ApplicationDirectory"
			echo "Headcrab Updater Now In Your Applications Menu"
			echo "Can Open Up Headcrab Updater To Update To Latest Version."
	}
        
    SteamOSClientCheck(){
        if [ -f "steam_client_steamdeck_stable_steamrt64.manifest" ]; then
            versionnumber=$(grep '"version"' steam_client_steamdeck_stable_steamrt64.manifest | awk -F'"' '{print $4}')
            echo "SteamClientChannel: Stable"
        elif [ -f steam_client_steamdeck_publicbeta_steamrt64.manifest ]; then
            versionnumber=$(grep '"version"' steam_client_steamdeck_publicbeta_steamrt64.manifest | awk -F'"' '{print $4}')
			echo "SteamClientChannel: Beta"
			echo "Reverting To Stable Client With DGSC"
		else
			echo "Unknown Version Number"
        fi
            echo "SteamClientType: SteamOS"
        }
		
	BazziteClientCheck(){
        if [ -f "steam_client_steamdeck_stable_steamrt64.manifest" ]; then
            versionnumber=$(grep '"version"' steam_client_steamdeck_stable_steamrt64.manifest | awk -F'"' '{print $4}')
            echo "SteamClientChannel: Stable (Bazzite-Deck)"
        elif [ -f steam_client_steamdeck_publicbeta_steamrt64.manifest ]; then
            versionnumber=$(grep '"version"' steam_client_steamdeck_publicbeta_steamrt64.manifest | awk -F'"' '{print $4}')
            echo "SteamClientChannel: Beta (Bazzite-Deck)"
		elif [ -f "steam_client_steamrt64.manifest" ]; then
            versionnumber=$(grep '"version"' steam_client_steamrt64.manifest | awk -F'"' '{print $4}')
            echo "SteamClientChannel: Stable (Bazzite-Desktop)"
		else
            versionnumber=$(grep '"version"' steam_client_publicbeta_steamrt64.manifest | awk -F'"' '{print $4}')
            echo "SteamClientChannel: Beta (Bazzite-Desktop)"
        fi
            echo "SteamClientType: Bazzite"
        }
		
		AnataseClientCheck(){
        if [ -f "steam_client_steamdeck_stable_steamrt64.manifest" ]; then
            versionnumber=$(grep '"version"' steam_client_steamdeck_stable_steamrt64.manifest | awk -F'"' '{print $4}')
            echo "SteamClientChannel: Stable (Anatase-Deck)"
        elif [ -f "steam_client_steamdeck_publicbeta_steamrt64.manifest" ]; then
            versionnumber=$(grep '"version"' steam_client_steamdeck_publicbeta_steamrt64.manifest | awk -F'"' '{print $4}')
            echo "SteamClientChannel: Beta (Anatase-Deck)"
        elif [ -f "steam_client_steamrt64.manifest" ]; then
            versionnumber=$(grep '"version"' steam_client_steamrt64.manifest | awk -F'"' '{print $4}')
            echo "SteamClientChannel: Stable (Anatase)"
        elif [ -f "steam_client_steamrt64" ]; then
            versionnumber=$(grep '"version"' steam_client_steamrt64 | awk -F'"' '{print $4}')
            echo "SteamClientChannel: Stable (Anatase)"
        elif [ -f "steam_client_publicbeta_steamrt64.manifest" ]; then
            versionnumber=$(grep '"version"' steam_client_publicbeta_steamrt64.manifest | awk -F'"' '{print $4}')
            echo "SteamClientChannel: Beta (Anatase)"
        else
            versionnumber="unknown"
            echo "SteamClientChannel: Unknown (Anatase)"
        fi
        echo "SteamClientType: Anatase"
    }
	
	CachyClientCheck(){
        if [ -f "steam_client_steamdeck_stable_steamrt64.manifest" ]; then
            versionnumber=$(grep '"version"' steam_client_steamdeck_stable_steamrt64.manifest | awk -F'"' '{print $4}')
            echo "SteamClientChannel: Stable (CachyOS-Handheld)"
        elif [ -f steam_client_steamdeck_publicbeta_steamrt64.manifest ]; then
            versionnumber=$(grep '"version"' steam_client_steamdeck_publicbeta_steamrt64.manifest | awk -F'"' '{print $4}')
            echo "SteamClientChannel: Beta (CachyOS-Handheld)"
		elif [ -f "steam_client_steamrt64.manifest" ]; then
            versionnumber=$(grep '"version"' steam_client_steamrt64.manifest | awk -F'"' '{print $4}')
            echo "SteamClientChannel: Stable (CachyOS-Desktop)"
		else
            versionnumber=$(grep '"version"' steam_client_publicbeta_steamrt64.manifest | awk -F'"' '{print $4}')
            echo "SteamClientChannel: Beta (CachyOS-Desktop)"
        fi
            echo "SteamClientType: CachyOS"
        }

    FlatpakClientCheck(){
        if [ -f "steam_client_steamrt64.manifest" ]; then
            versionnumber=$(grep '"version"' steam_client_steamrt64.manifest | awk -F'"' '{print $4}')
            echo "SteamClientChannel: Stable"
        else
            versionnumber=$(grep '"version"' steam_client_publicbeta_steamrt64.manifest | awk -F'"' '{print $4}')
            echo "SteamClientChannel: Beta"
        fi
            echo "SteamClientType: Flatpak"
        }
	
	ArmadaClientCheck(){
        if [ -f "steam_client_steamdeck_stable_linuxarm64.manifest" ]; then
            versionnumber=$(grep '"version"' steam_client_steamdeck_stable_linuxarm64.manifest | awk -F'"' '{print $4}')
            echo "SteamClientChannel: Stable"
        else
            versionnumber=$(grep '"version"' steam_client_steamdeck_publicbeta_linuxarm64.manifest | awk -F'"' '{print $4}')
            echo "SteamClientChannel: Beta"
        fi
            echo "SteamClientType: ArmadaOS"
        }

    NativeClientCheck(){
        if [ -f "steam_client_steamrt64.manifest" ]; then
            versionnumber=$(grep '"version"' steam_client_steamrt64.manifest | awk -F'"' '{print $4}')
            echo "SteamClientChannel: Stable"
        else
            versionnumber=$(grep '"version"' steam_client_publicbeta_steamrt64.manifest | awk -F'"' '{print $4}')
            echo "SteamClientChannel: Beta"
        fi
            echo "SteamClientType: Native"
        }
		
	VoidClientCheck(){
        if [ -f "steam_client_steamrt64.manifest" ]; then
            versionnumber=$(grep '"version"' steam_client_steamrt64.manifest | awk -F'"' '{print $4}')
            echo "SteamClientChannel: Stable"
        else
            versionnumber=$(grep '"version"' steam_client_publicbeta_steamrt64.manifest | awk -F'"' '{print $4}')
            echo "SteamClientChannel: Beta"
        fi
            echo "SteamClientType: Void"
        }
		
    CheckClientInfo(){
        echo "SteamClientInfo:"
        wheresteampackage
        if steamoscheck; then
            SteamOSClientCheck
		elif bazzitecheck; then
            BazziteClientCheck
		elif anatasecheck; then
            AnataseClientCheck
        elif armadacheck; then
            ArmadaClientCheck
		elif cachyoscheck; then
			CachyClientCheck
		elif voidcheck; then
			VoidClientCheck
        elif flatpakcheck; then
            FlatpakClientCheck
        else
            NativeClientCheck
        fi
            echo "SteamClientVersion: $versionnumber"
            }
    
    CheckHeadcrabCompatibility(){
            echo "=================================================="
        CheckClientInfo
        if [[ "$versionnumber" == "$HeadcrabCompatibleClientVer" ]]; then
            echo "ClientCompatCheck: SteamClientVersion Compatible"
            echo "================================================="
            clientinstall
        else
            echo "ClientCompatCheck: SteamClientVersion Incompatible"
            echo "=================================================="
            echo "Bootstrapping Injector"
            clientdowngrade
            clientinstall
        fi
        }

    preinstallchecks(){
        InstallVoidDeps
		InstallDebianDeps
		InstallArchDeps
        RemoveArchPkg
        DisableSLSsteamPath
        }

    InstallDebianDeps() {	    
	    if debiancheck; then

		if apt-cache search --names-only '^libcurl4t64$' | grep -q "libcurl4t64"; then
		    pkg_name="libcurl4t64"
		else
		    pkg_name="libcurl4"
		fi
		target_pkg="${pkg_name}:i386"

		if dpkg -s "$target_pkg" >/dev/null 2>&1; then
		    echo -e "$target_pkg already installed"
		    return 0
		fi

		if ! dpkg --print-foreign-architectures | grep -q "i386"; then
		    echo "Adding i386 architecture..."
		    sudo dpkg --add-architecture i386
		    sudo apt-get update >/dev/null 2>&1
		fi

		if sudo apt-get install -y "$target_pkg" >/dev/null 2>&1; then
		    echo -e "$target_pkg installed successfully"
		else
		    echo -e "$target_pkg failed to install"
		fi

        fi
	    }
		
		InstallVoidDeps(){
        if voidcheck; then
            if ! command -v xbps-install >/dev/null 2>&1; then
                echo "Void Linux detected but xbps-install was not found in PATH"
                return 1
            fi

            local pkg cmd install_cmd
            local missing_pkgs=()
            local missing_cmds=()

            for pkg in wget curl grep gawk sed 7zip; do
                case "$pkg" in
                    gawk) cmd="awk" ;;
                    7zip) cmd="7z" ;;
                    *) cmd="$pkg" ;;
                esac

                if ! command -v "$cmd" >/dev/null 2>&1; then
                    missing_pkgs+=("$pkg")
                fi
            done

            if [ "${#missing_pkgs[@]}" -eq 0 ]; then
                echo "Void dependencies already installed"
                return 0
            fi

            if [ "$(id -u)" -eq 0 ]; then
                install_cmd="xbps-install"
            elif command -v sudo >/dev/null 2>&1; then
                install_cmd="sudo xbps-install"
            else
                echo "Void dependencies missing: ${missing_pkgs[*]}"
                echo "Install them with: xbps-install ${missing_pkgs[*]}"
                echo "Re-run as root or install sudo for automatic dependency installation"
                return 1
            fi

            echo "Installing missing Void dependencies: ${missing_pkgs[*]}"
            if ! $install_cmd -y "${missing_pkgs[@]}"; then
                echo "Failed to install Void dependencies: ${missing_pkgs[*]}"
                return 1
            fi

            for pkg in wget curl grep gawk sed 7zip; do
                case "$pkg" in
                    gawk) cmd="awk" ;;
                    7zip) cmd="7z" ;;
                    *) cmd="$pkg" ;;
                esac

                if ! command -v "$cmd" >/dev/null 2>&1; then
                    missing_cmds+=("$cmd")
                fi
            done

            if [ "${#missing_cmds[@]}" -ne 0 ]; then
                echo "Void dependencies still missing after install: ${missing_cmds[*]}"
                return 1
            fi

            echo "Void dependencies installed successfully"
        fi
    }
	
	InstallArchDeps(){
		if archcheck; then
		 local packages=("wget" "curl" "grep" "awk" "sed" "7zip")
	    local to_install=()
	
	    for pkg in "${packages[@]}"; do
	        if ! pacman -Qs "$pkg" &>/dev/null; then
	            to_install+=("$pkg")
	        fi
	    done
	
	    if [ ${#to_install[@]} -eq 0 ]; then
	        echo "All required packages are already installed."
	    else
	        echo "Installing missing packages: ${to_install[*]}"
	        sudo pacman -S "${to_install[@]}" --noconfirm
	    fi
		fi
	}

    InstallFlatpakDep(){
        if command -v flatpak >/dev/null 2>&1; then
            return 0
        fi

        echo "Cloud Redirect requires Flatpak. Installing..."

        if archcheck; then
            sudo pacman -S --needed --noconfirm flatpak
        elif debiancheck; then
            sudo apt-get install -y flatpak
        elif voidcheck; then
            if [ "$(id -u)" -eq 0 ]; then
                xbps-install -y flatpak
            elif command -v sudo >/dev/null 2>&1; then
                sudo xbps-install -y flatpak
            else
                echo "Flatpak is required for Cloud Redirect"
                return 1
            fi
        else
            echo "Flatpak is required for Cloud Redirect"
            return 1
        fi
    }

    RemoveArchPkg(){
        if archcheck; then
        installed_pkgs=$(pacman -Qq | grep -E '^slssteam(-git)?$' || true)
        if [ -n "$installed_pkgs" ]; then
            echo "Headcrab Will Transition To The Install To One That Can Seemlessly Update."
			echo "This Will Replace The System Package Of SLSsteam With One That Is Local."
            echo "Uninstalling Arch packages: $installed_pkgs"
            sudo pacman -Rns --noconfirm $installed_pkgs
        fi
        fi
    }

    DisableSLSsteamPath(){
        local local_target="$SLSsteamInstallDir/path/steam"
        local flatpak_target="$FlatpakSLSsteamInstallDir/path/steam"
        local acted=0

        if [ -e "$flatpak_target" ]; then
            echo "Found: $flatpak_target"
            echo "Renaming $flatpak_target -> ${flatpak_target}.bak"
            mv -- "$flatpak_target" "${flatpak_target}.bak"
            acted=1
        fi

        if [ -e "$local_target" ]; then
            echo "Found: $local_target"
            echo "Renaming $local_target -> ${local_target}.bak"
            mv -- "$local_target" "${local_target}.bak"
            acted=1
        fi

        if [ "$acted" -eq 0 ]; then
            echo "Not present: $flatpak_target"
            echo "Not present: $local_target"
        fi
    }
	
    TrashiteWatMani(){
		wheresteampackage
		if [ -f "steam_client_steamdeck_stable_steamrt64.installed" ]; then
			echo "Headcrab Downloading Bazzite-Deck Client Manifest"
			wget -O steam_client_steamdeck_stable_steamrt64.manifest "$DeckClientManifest" &> /dev/null
		else
			echo "Headcrab Downloading Bazzite-Desktop Client Manifest"
			wget -O steam_client_steamrt64.manifest "$LinuxClientManifest" &> /dev/null
		fi
			echo "" &> /dev/null
		}

	CachyWatMani(){
		wheresteampackage
		if [ -f "steam_client_steamdeck_stable_steamrt64.installed" ]; then
			echo "Headcrab Downloading CachyOS-Handheld Client Manifest"
			wget -O steam_client_steamdeck_stable_steamrt64.manifest "$DeckClientManifest" &> /dev/null
		else
			echo "Headcrab Downloading CachyOS-Desktop Client Manifest"
			wget -O steam_client_steamrt64.manifest "$LinuxClientManifest" &> /dev/null
		fi
			echo "" &> /dev/null
		}
	
	AnataseWatMani(){
        wheresteampackage
        if [ -f "steam_client_steamdeck_stable_steamrt64.installed" ]; then
            echo "Headcrab Downloading Anatase-Deck Client Manifest"
            wget -O steam_client_steamdeck_stable_steamrt64.manifest "$DeckClientManifest" &> /dev/null
        else
            echo "Headcrab Downloading Anatase Client Manifest"
            wget -O steam_client_steamrt64.manifest "$LinuxClientManifest" &> /dev/null
        fi
			echo "" &> /dev/null
        }
		
	ArmadaWatMani(){
        wheresteampackage
        if [ -f "steam_client_steamdeck_stable_linuxarm64.installed" ]; then
            echo "Headcrab Downloading Armada Client Manifest"
            wget -O steam_client_steamdeck_stable_linuxarm64.manifest "$Aarch64ClientManifest" &> /dev/null
        else
            echo "Headcrab Downloading Armada Client Manifest"
            wget -O steam_client_steamdeck_stable_linuxarm64.manifest "$Aarch64ClientManifest" &> /dev/null
        fi
			echo "" &> /dev/null
        }

    ArmadaClearBeta(){
        wheresteampackage
        mv -f beta beta.bak &> /dev/null
        echo "" &> /dev/null
    }

    ArmadaRestoreBeta(){
        wheresteampackage
        mv -f beta.bak beta &> /dev/null
        echo "" &> /dev/null
    }

    DownloadClientManifest(){
	    if steamoscheck; then
	        echo "Headcrab Downloading Steamos Client Manifest.."
	        wget -O steam_client_steamdeck_stable_steamrt64.manifest "$DeckClientManifest" &> /dev/null
		elif bazzitecheck; then
			TrashiteWatMani
        elif armadacheck; then
            ArmadaWatMani
		elif anatasecheck; then
            AnataseWatMani
		elif cachyoscheck; then
			CachyWatMani
	    else
	        echo "Headcrab Downloading Linux Client Manifest.."
	        wget -O steam_client_steamrt64.manifest "$LinuxClientManifest" &> /dev/null
	    fi
	        echo "Client Manifest Downloaded"
    }
                 
    prepdowngrade(){
        wheresteamcfg
        wheresteampackage
        DownloadClientManifest
        }
        
clientinstall(){
        echo "the headcrab latches on the steam process.."
		createsteamcfg
        if steamoscheck; then
            echo "Steamos Detected"
            echo "Headcrab Bootstrapping SLSsteam.."
           export_sls wheresteam -exitsteam
		elif bazzitecheck; then
			echo "Bazzite Detected"
            echo "Headcrab Bootstrapping SLSsteam.."
           export_sls wheresteam -exitsteam
		elif armadacheck; then
			echo "Armada Detected"
            echo "Headcrab Bootstrapping SLSsteam.."
           export_sls wheresteam -exitsteam
		elif anatasecheck; then
            echo "Anatase Detected"
            echo "Headcrab Bootstrapping SLSsteam.."
            export_sls wheresteam -clearbeta -exitsteam
		elif cachyoscheck; then
			echo "CachyOS Detected"
            echo "Headcrab Bootstrapping SLSsteam.."
           export_sls wheresteam -exitsteam
        elif flatpakcheck; then
            echo "Headcrab Bootstrapping SLSsteam.."  
			export_sls wheresteam -clearbeta steam://exit
		elif voidcheck; then
			echo "Void Linux"
			echo "Headcrab Bootstrapping SLSsteam.."  
			export_sls wheresteam -clearbeta -exitsteam
		else
			export_sls wheresteam -clearbeta -exitsteam &> /dev/null
        fi
            echo "" &> /dev/null
            }

        
    clientdowngrade(){
        prepdowngrade
        overideupdate
        }
        
    nuketheclient(){
                killall -w steam | true
            }
        
    wheresteam(){
        if [ -d "$FlatpakSteamInstallDir" ]; then
                flatpak run com.valvesoftware.Steam "$@" &> /dev/null
        else
                steam "$@" &> /dev/null
            fi
                echo "" &> /dev/null
            }
            
    wheresteamdir(){
        if [ -d "$FlatpakSteamInstallDir" ]; then
                mkdir -p "$FlatpakSLSsteamInstallDir"
				mkdir -p "$FlatpakCloudRedirectDir"
                cp -f "$InstallDir"/SLSsteam.so "$FlatpakSLSsteamInstallDir"/
        else
                 mkdir -p "$CloudRedirectDir"
				 mkdir -p "$SLSsteamInstallDir"
                 mkdir -p "$SLSsteamConfigDir"
                 cp -f "$InstallDir"/SLSsteam.so "$SLSsteamInstallDir/"
            fi
				echo "" &> /dev/null
            }
            
    wheresteamcfg(){
        if [ -d "$FlatpakSteamInstallDir" ]; then
               cd "$FlatpakSteamInstallDir"/
			   echo "" &> .steam-enable-steamrt64-client
			   rm .steam-disable-steamrt64-client &> /dev/null
        else
                cd "$SteamInstallDir"/
				echo "" &> .steam-enable-steamrt64-client
			   rm .steam-disable-steamrt64-client &> /dev/null
            fi
                echo "" &> /dev/null
            }
			
	wheresteampackage(){
        if [ -d "$FlatpakSteamInstallDir" ]; then
               cd "$FlatpakSteamInstallDir"/package
        else
                cd "$SteamInstallDir"/package
            fi
                echo "" &> /dev/null
            }

    whereSLSsteamconfig(){
        local config_dir="$SLSsteamConfigDir"
        if flatpakcheck; then
            config_dir="$FlatpakSLSsteamConfigDir"
        fi
        mkdir -p "$config_dir" && cd "$config_dir"
    }

    updateSLSsteamConfig(){
        (
            local latest_config="$1"
            local config_file
            local merged_config
            local backup_base
            local backup
            local suffix=1

            if [ ! -f "$latest_config" ] || ! grep -q '^DisableFamilyShareLock:' "$latest_config"; then
                echo "SLSsteam Config Template Is Invalid"
                return 1
            fi

            whereSLSsteamconfig || return 1
            config_file="$PWD/config.yaml"
            merged_config=$(mktemp "${config_file}.tmp.XXXXXX") || return 1

            if [ ! -f "$config_file" ]; then
                if ! cp "$latest_config" "$merged_config" ||
                   ! mv -nT "$merged_config" "$config_file" || [ -e "$merged_config" ]; then
                    rm -f "$merged_config"
                    return 1
                fi
                echo "SLSsteam Config Created"
                return 0
            fi

            if ! awk '
                FILENAME == ARGV[1] {
                    if ($0 ~ /^[A-Za-z_][A-Za-z0-9_]*:/) {
                        key = $0
                        sub(/:.*/, "", key)
                        current = key
                        present[key] = 1
                        saved[key] = $0 ORS
                        next
                    }

                    if (current != "" && $0 ~ /^[[:space:]]+/) {
                        saved[current] = saved[current] $0 ORS
                    }
                    next
                }

                /^[A-Za-z_][A-Za-z0-9_]*:/ {
                    key = $0
                    sub(/:.*/, "", key)

                    printf "%s", prefix
                    prefix = ""

                    if (key in present) {
                        printf "%s", saved[key]
                        use_template = 0
                    } else {
                        print
                        use_template = 1
                    }

                    have_key = 1
                    next
                }

                have_key && /^[[:space:]]+/ {
                    if (use_template) {
                        print
                    }
                    next
                }

                {
                    prefix = prefix $0 ORS
                }

                END {
                    printf "%s", prefix
                }
            ' "$config_file" "$latest_config" > "$merged_config"; then
                echo "SLSsteam Config Update Failed"
                rm -f "$merged_config"
                return
            fi

            if ! grep -q '^DisableFamilyShareLock:' "$merged_config"; then
                echo "SLSsteam Config Update Failed"
                rm -f "$merged_config"
                return
            fi

            if cmp -s "$config_file" "$merged_config"; then
                echo "SLSsteam Config Is Up To Date"
                rm -f "$merged_config"
                return
            fi

            backup_base="${config_file}.headcrab-$(date +%Y%m%d-%H%M%S)"
            backup="$backup_base"

            while [ -e "$backup" ]; do
                backup="${backup_base}-${suffix}"
                suffix=$((suffix + 1))
            done

            cp -a "$config_file" "$backup"
            chmod --reference="$config_file" "$merged_config" 2>/dev/null || true
            mv -f "$merged_config" "$config_file"

            echo "SLSsteam Config Updated"
            echo "Config Backup: $backup"
        )
    }
            
    overideupdate(){
        echo "the headcrab latches on the steam process.."
        if steamoscheck; then
            echo "Steamos Detected"
            createsteamcfg
            echo "Headcrab Connecting to The Updater.."
            wheresteam  -forcesteamupdate -forcepackagedownload  -exitsteam &> /dev/null
		elif bazzitecheck; then
			echo "Bazzite Detected"
            createsteamcfg
            echo "Headcrab Connecting to The Updater.."
            wheresteam  -forcesteamupdate -forcepackagedownload  -exitsteam &> /dev/null
        elif armadacheck; then
            echo "Armada Detected"
            createsteamcfg
            ArmadaClearBeta
            echo "Headcrab Connecting to The Updater.."
            /usr/libexec/armada/launch-steam -forcesteamupdate -forcepackagedownload  -exitsteam &> /dev/null
            ArmadaRestoreBeta
        else
            createsteamcfg
            echo "Headcrab Connecting to The Updater.."
            wheresteam  -forcesteamupdate -forcepackagedownload  -exitsteam &> /dev/null
        fi
            echo "Compatible Update Applied Via Headcrab_dgsc"
            }
            
    checkforsteamcfg(){
    echo "the headcrab approaches.."
    wheresteamcfg
        nuketheclient
        CheckHeadcrabCompatibility
        conditioncheck
        }

    downloadSLSsteam(){
            echo "Downloading Latest SLSsteam.."
            mkdir -p "$SCRIPT_DIR"/SLSsteam_Download
            cd SLSsteam_Download
            local TAG
            TAG=$(curl -sSL --connect-timeout 15 --max-time 30 \
                -o /dev/null -w "%{url_effective}" \
                "https://github.com/AceSLS/SLSsteam/releases/latest" 2>/dev/null)
            TAG="${TAG##*/}"
            local arch
            arch=$(uname -m)
        if [ "$arch" = "x86_64" ]; then
            wget -O SLSsteam-Any.7z \
                "https://runn.i.ng/AceSLS/SLSsteam/releases/download/$TAG/SLSsteam-x86_64-Any-release.7z" &> /dev/null
        else [ "$arch" = "aarch64" ]
            wget -O SLSsteam-Any.7z \
                "https://runn.i.ng/AceSLS/SLSsteam/releases/download/$TAG/SLSsteam-AArch64-Any-release.7z" &> /dev/null
        fi   
        }
		
		downloadnetsock(){
			local arch
            arch=$(uname -m)
		if [ "$arch" = "x86_64" ]; then
            echo "Downloading Latest Netsock Lib.."
            mkdir -p ~/.config/SLSsteam/tools/netsock
            cd ~/.config/SLSsteam/tools/netsock
            wget -O netsock.so \
                "$netsockx86_64" &> /dev/null
                echo "Downloaded Latest Netsock Lib."
				cd "$SCRIPT_DIR"/
		else [ "$arch" = "aarch64" ]
			echo "Skipping Netsock Installation Incompatibile Architecture Detected"
			cd "$SCRIPT_DIR"/
		fi
        }
    
    export_sls(){
        if [ -d "$FlatpakSteamInstallDir" ]; then
                copySLSsteam
                LD_AUDIT=$HOME/.var/app/com.valvesoftware.Steam/.local/share/SLSsteam/SLSsteam.so "$@"
        else
                copySLSsteam
                LD_AUDIT=$HOME/.local/share/SLSsteam/SLSsteam.so "$@"
        fi
                echo &> /dev/null
                }

    extractSLSsteam(){
		downloadnetsock
        downloadSLSsteam
         7z x "$SCRIPT_DIR"/SLSsteam_Download/SLSsteam-Any.7z -aoa > /dev/null
         updateSLSsteamConfig "$SCRIPT_DIR/SLSsteam_Download/res/config.yaml"
         mv -f tools "$InstallDir"/tools
         rm -rf res
         rm setup.sh
         rm -rf docs
         rm SLSsteam-Any.7z
		 echo "SLSsteam Downloaded: Latest"
		 cd "$InstallDir/"
         }

    copySLSsteam(){
        extractSLSsteam
        wheresteamdir
        rm -rf "$InstallDir"
        }

    InstallSLSsteam(){
        echo "Installing SLSsteam..."
        if [ -d "$SLSsteamInstallDir" ]; then
          copySLSsteam
        else
            copySLSsteam
        fi
            echo "" &> /dev/null
        }
        
    whereCR_Install(){
       if [ -d "$FlatpakCloudRedirectDir" ]; then
               cd "$FlatpakSteamInstallDir"
        else
                cd "$CloudRedirectDir"
            fi
                echo "" &> /dev/null
                }
    
    crinstall(){
      if crconfigcheck; then
        InstallFlatpakDep || return 1
        echo "Downloading Latest Cloud Redirect Library"
        whereCR_Install
		 echo "Installing Cloud Redirect App"
		    flatpak remote-delete --user cloudredirect --force
		    flatpak remote-add --user --if-not-exists flathub $flathub
		    flatpak --user update --appstream --noninteractive
		    flatpak install --user flathub org.kde.Platform//6.10 --assumeyes --noninteractive
		    update-desktop-database
        #wget -O cloud_redirect.so "$CloudRedirectLib" &> /dev/null
		#wget -O cloud_redirect_cli "$CloudRedirectCLI" &> /dev/null
		#chmod 777 cloud_redirect_cli
        #echo "Latest Cloud Redirect Library Downloaded"
      else
        echo "User Is Not Using Cloud Redirect Skipping.."
      fi
        echo "" &> /dev/null
        }
        
        
    editconfig(){
        whereSLSsteamconfig || return 1
            if steamoscheck; then
				echo "Steamos Detected Enabled Safemode"
				sed -i "s/^SafeMode:.*/SafeMode: yes/" config.yaml
				sed -i "s/^NotifyInit:.*/NotifyInit: yes/" config.yaml
				sed -i "s/^DisableFamilyShareLock:.*/DisableFamilyShareLock: no/" config.yaml
				echo "config patched" > .headcrabd
			elif cachyoscheck; then
				echo "Cachy OS Detected Adjusted Loglevel"
				sed -i "s/^LogLevels:.*/LogLevels: 0xff/" config.yaml
				sed -i "s/^SafeMode:.*/SafeMode: no/" config.yaml
				sed -i "s/^DisableFamilyShareLock:.*/DisableFamilyShareLock: no/" config.yaml
				echo "config patched" > .headcrabd
			else
			    sed -i "s/^DisableFamilyShareLock:.*/DisableFamilyShareLock: no/" config.yaml
                sed -i "s/^SafeMode:.*/SafeMode: no/" config.yaml
				echo "config patched" > .headcrabd
            fi
            }

    createsteamcfg(){
    wheresteamcfg
    if [ -f "steam.cfg" ]; then
        echo "steam.cfg Found Skipping Creation Process.."
    else
        cat << 'EOF' > steam.cfg
BootStrapperInhibitAll=enable
BootStrapperForceSelfUpdate=disable
EOF
    fi
        echo "" &> /dev/null
    }

    patchsteam(){
        if [ -d "$FlatpakSteamInstallDir" ]; then
                patchflatpaksteam
        elif armadacheck; then
            patcharmadasteam
        else
                patchlocalsteam
        fi
        }

        
    checkcrsteam(){
      if crconfigcheck; then
        echo "Fetching Headcrab-CR Client"
        cd "$SteamInstallDir/"
        rm steam.sh
        wget -O steam.sh "$Headcrab_Native_CR" &> /dev/null
        echo "Patched Client With Headcrab-CR"
      else
        echo "Fetching Headcrab Client"
        cd "$SteamInstallDir/"
        rm steam.sh
        wget -O steam.sh "$Headcrab_Native" &> /dev/null
        echo "Patched Client With Headcrab"
      fi
        echo "" &> /dev/null
        }
        
    checkcrflatpaksteam(){
      if crconfigcheck; then
        echo "Fetching Headcrab-CR Client"
        cd "$FlatpakSteamInstallDir/"
        rm steam.sh
        wget -O steam.sh "$Headcrab_Flatpak_CR" &> /dev/null
        echo "Patched Client With Headcrab-CR"
      else
        echo "Fetching Headcrab Client"
        cd "$FlatpakSteamInstallDir/"
        rm steam.sh
        wget -O steam.sh "$Headcrab_Flatpak" &> /dev/null
        echo "Patched Client With Headcrab"
      fi
        echo "" &> /dev/null
        }
        
    patchflatpaksteam(){
        cd "$FlatpakSteamInstallDir/"
        wget -O client.sh "$Headcrab_Client" &> /dev/null
            chmod 777 steam.sh
            checkcrflatpaksteam
            chmod 555 steam.sh
			chmod +x client.sh
            echo "SLSSteamInstallType: Flatpak"
        }
	  
	  patcharmadasteam(){
        if [ -f "$HOME/.config/gamescope-session-plus/sessions.d/steam" ]; then
            echo "Wrapper Exists Skipping Creation.."
        else
        mkdir -p ~/.config/gamescope-session-plus/sessions.d && cat > ~/.config/gamescope-session-plus/sessions.d/steam <<'EOF'
export LD_AUDIT="$HOME/.local/share/SLSsteam/SLSsteam.so"
EOF
        fi
    mkdir -p ~/.local/bin && cat > ~/.local/bin/steam <<'EOF'
#!/usr/bin/bash
export LD_AUDIT="$HOME/.local/share/SLSsteam/SLSsteam.so"
exec /usr/libexec/armada/launch-steam --desktop "$@"
EOF
    chmod +x ~/.local/bin/steam
    mkdir -p ~/.local/share/applications && cat > ~/.local/share/applications/steam.desktop <<'EOF'
[Desktop Entry]
Type=Application
Name=Steam
Exec=env LD_AUDIT=/var/home/armada/.local/share/SLSsteam/SLSsteam.so /usr/libexec/armada/launch-steam --desktop %U
Icon=steam
Terminal=false
Categories=Game;
MimeType=x-scheme-handler/steam;
StartupWMClass=steam
EOF
    }

    patchlocalsteam(){
        cd "$SteamInstallDir/"
        wget -O client.sh "$Headcrab_Client" &> /dev/null
        chmod 777 steam.sh
			checkcrsteam
			chmod 555 steam.sh
			chmod +x client.sh
        	echo "SLSsteamInstallType: Native"
        }

    checkcrstatus(){
        if crconfigcheck; then
            echo "CloudRedirectStatus: Enabled"
        else
            echo "CloudRedirectStatus: Disabled"
        fi
            echo "" &> /dev/null
            }

        conditioncheck(){
            crinstall
            echo "Checking Conditions.."
            echo "=================================================="
			echo "HeadcrabClient: $SLSARCH"
            editconfig
            patchsteam
            echo "BlockedClientUpdates: Enabled"
            checkcrstatus
            echo "=================================================="
            }

    main(){
		headcrab_logo
        preinstallchecks
		SetupHeadcrab_Updater
        checkforsteamcfg
        }

    main
