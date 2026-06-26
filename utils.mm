
#import <Foundation/Foundation.h>

#import <dlfcn.h>

#import "utils.h"


void CopyAllDisplayModes(CGDirectDisplayID display, modes_D4** modes, int* cnt)
{
	int nModes;
	CGSGetNumberOfDisplayModes(display, &nModes);
	
	if(nModes)
		*cnt = nModes;
	
	if(!modes)
		return;
		
	*modes = (modes_D4*) malloc(sizeof(modes_D4)* nModes);
	for(int i=0; i<nModes; i++)
	{
		
		CGSGetDisplayModeDescriptionOfLength(display, i, &(*modes)[i], 0xD4);
	}
}

bool SetDisplayModeNum(CGDirectDisplayID display, int modeNum)
{
	CGDisplayConfigRef config;
	CGError err = CGBeginDisplayConfiguration(&config);
	if(err != kCGErrorSuccess)
	{
		fprintf(stderr, "RDM: CGBeginDisplayConfiguration failed (CGError %d)\n", err);
		return false;
	}
	CGSConfigureDisplayMode(config, display, modeNum);
	// kCGConfigurePermanently keeps the original RDM behaviour: the chosen mode
	// survives logout/reboot. The config token is consumed by Complete, so on
	// failure we just report it (it cannot be cancelled afterwards).
	err = CGCompleteDisplayConfiguration(config, kCGConfigurePermanently);
	if(err != kCGErrorSuccess)
		fprintf(stderr, "RDM: CGCompleteDisplayConfiguration failed (CGError %d)\n", err);
	return err == kCGErrorSuccess;
}