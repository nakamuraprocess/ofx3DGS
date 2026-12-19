#pragma once

#include "ofMain.h"
#include "ofx3DGS.h"


class ofApp : public ofBaseApp {
public:
	void setup() override;
	void update() override;
	void draw() override;

private:
	ofx3DGS splat;
};
