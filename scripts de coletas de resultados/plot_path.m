clear all, close all, clc;

pathFileID = fopen('drone 0.txt', 'r');

path = [];
line = [];
for lines = 1:1:11149
    line = fscanf(pathFileID, '%f,'); 
    line = transpose(line);
    path = [path; line]; 
end

plot3(path(:,2),path(:,4),path(:,3))