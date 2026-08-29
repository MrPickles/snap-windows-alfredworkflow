use framework "AppKit"
use scripting additions

property studioDisplayName : "Studio Display"
property transitionAttempts : 100
property transitionPollInterval : 0.1

on primaryDisplayIsStudioDisplay()
	set screenList to current application's NSScreen's screens()
	if (screenList's |count|()) is 0 then return false

	set primaryScreen to screenList's objectAtIndex:0
	return ((primaryScreen's localizedName()) as text) is studioDisplayName
end primaryDisplayIsStudioDisplay

on waitForObsidianWindow()
	repeat transitionAttempts times
		tell application "System Events"
			if exists process "Obsidian" then
				tell process "Obsidian"
					if (count of windows) > 0 then return true
				end tell
			end if
		end tell
		delay transitionPollInterval
	end repeat

	return false
end waitForObsidianWindow

on obsidianHasFullscreenWindow()
	tell application "System Events"
		tell process "Obsidian"
			repeat with obsidianWindow in windows
				try
					if value of attribute "AXFullScreen" of obsidianWindow then return true
				end try
			end repeat
		end tell
	end tell

	return false
end obsidianHasFullscreenWindow

on setObsidianFullscreen(targetState)
	tell application "System Events"
		tell process "Obsidian"
			set targetWindow to missing value

			if targetState then
				set largestArea to -1
				repeat with obsidianWindow in windows
					try
						set windowSize to size of obsidianWindow
						set windowArea to (item 1 of windowSize) * (item 2 of windowSize)
						if windowArea > largestArea then
							set largestArea to windowArea
							set targetWindow to contents of obsidianWindow
						end if
					end try
				end repeat
			else
				repeat with obsidianWindow in windows
					try
						if value of attribute "AXFullScreen" of obsidianWindow then
							set targetWindow to contents of obsidianWindow
							exit repeat
						end if
					end try
				end repeat
			end if

			if targetWindow is missing value then error "Could not find Obsidian's content window."
			set value of attribute "AXFullScreen" of targetWindow to targetState
		end tell
	end tell
end setObsidianFullscreen

on waitForObsidianFullscreen(targetState)
	repeat transitionAttempts times
		try
			if obsidianHasFullscreenWindow() is targetState then return true
		end try
		delay transitionPollInterval
	end repeat

	return false
end waitForObsidianFullscreen

on activateObsidianAndWaitForWindow()
	tell application "Obsidian" to activate
	if not waitForObsidianWindow() then error "Obsidian did not make a window available."
end activateObsidianAndWaitForWindow

on applyStudioDisplayLayout()
	activateObsidianAndWaitForWindow()

	if obsidianHasFullscreenWindow() then
		setObsidianFullscreen(false)
		if not waitForObsidianFullscreen(false) then error "Obsidian did not leave fullscreen in time."
	end if

	tell application "Google Chrome"
		activate
		if (count of windows) > 0 then set bounds of front window to {0, 30, 1475, 1440}
	end tell

	activateObsidianAndWaitForWindow()
	tell application "System Events"
		tell process "Obsidian"
			set targetWindow to missing value
			set largestArea to -1
			repeat with obsidianWindow in windows
				try
					set windowSize to size of obsidianWindow
					set windowArea to (item 1 of windowSize) * (item 2 of windowSize)
					if windowArea > largestArea then
						set largestArea to windowArea
						set targetWindow to contents of obsidianWindow
					end if
				end try
			end repeat

			if targetWindow is missing value then error "Could not find Obsidian's content window."
			set position of targetWindow to {1475, 30}
			set size of targetWindow to {1085, 1410}
			-- Reapply the origin in case macOS constrained it while resizing.
			set position of targetWindow to {1475, 30}
		end tell
	end tell
end applyStudioDisplayLayout

on applyPortableDisplayLayout()
	activateObsidianAndWaitForWindow()

	if not obsidianHasFullscreenWindow() then
		setObsidianFullscreen(true)
		if not waitForObsidianFullscreen(true) then error "Obsidian did not enter fullscreen in time."
	end if
end applyPortableDisplayLayout

if primaryDisplayIsStudioDisplay() then
	applyStudioDisplayLayout()
else
	applyPortableDisplayLayout()
end if
